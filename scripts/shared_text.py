"""Shared 1-bit font and typed text records compiled from authored TMX/characters."""
import hashlib
import json
import re
from pathlib import Path
import xml.etree.ElementTree as ET

import build_screen as s


def emit(label, data):
    return '\n'+label+'\n'+''.join('        fcb '+','.join(str(v) for v in data[i:i+32])+'\n' for i in range(0,len(data),32))


def apply_fixed_colour_runs(cells, runs):
    """Fixed overrides must still target text; named fields have a separate rule."""
    overridden = set()
    for run in runs:
        if not (0 <= run['colour'] <= 15 and 0 <= run['x'] < 40 and
                0 <= run['y'] < 24 and 1 <= run['width'] <= 40 - run['x']):
            raise ValueError(('invalid text run', run))
        for x in range(run['x'], run['x'] + run['width']):
            key = (run['screen'], run['y'] * 40 + x)
            if key not in cells:
                raise ValueError(('colour override is not a text cell', key))
            cells[key]['colour'] = run['colour']
            overridden.add(key)
    return overridden


class SharedText:
    def __init__(self, args, p):
        self.args, self.p = args, p
        self.hud_layout = args.hud_layout
        self.p2_hud_cells = set()
        self.hidden_p2_record_indices = set()
        for field_name in ('P2_LABEL', 'P2_SCORE'):
            field = self.hud_layout[field_name]
            x, y = (int(value) for value in field['cell'])
            width, height = (int(value) for value in field['size'])
            self.p2_hud_cells.update(
                (field_x, field_y)
                for field_y in range(y, y + height)
                for field_x in range(x, x + width)
            )
        config_path=getattr(args,'text_colours',None) or Path(__file__).resolve().parents[1]/'assets/arcade/text-colours.json'
        self.colours=json.loads(config_path.read_text())
        required={'score','high_score','part','bonus','special','extra','multiplier','instruction_points','instruction_special','instruction_extra','instruction_multiplier','instruction_multiplier_inactive','stage_part','stage_bonus','stage_name','stage_good_luck','ranking','name','game_over_score'}
        if set(self.colours['fields'])!=required:raise ValueError('text colour fields must match the documented contract')
        if any(type(v) is not int or not 1<=v<=15 for v in self.colours['fields'].values()):raise ValueError('dynamic text colours must be palette indices 1..15')
        gameplay_field_colours={
            'PART_LABEL':'part', 'PART_VALUE':'part',
            'P1_LABEL':'score',
            'P1_SCORE':'score',
            'P2_LABEL':None, 'P2_SCORE':None,
            'TOP_LABEL':'high_score',
            'TOP_SCORE':'high_score',
            'VEGETABLE_EQUALS':'bonus', 'VEGETABLE_VALUE':'bonus',
        }
        self.gameplay_hud_colours={}
        for field_name,colour_name in gameplay_field_colours.items():
            field=self.hud_layout[field_name]
            x,y=field['cell'];width,height=field['size']
            colour=0 if colour_name is None else self.colours['fields'][colour_name]
            for field_y in range(y,y+height):
                for field_x in range(x,x+width):
                    self.gameplay_hud_colours[(field_x,field_y)]=colour
        chars=s.load_chars(args.chars)
        self.font=[];self.records=[]
        def mask(rows):return bytes(sum(bool(v)<<(7-x) for x,v in enumerate(row)) for row in rows)
        for code in range(36):
            value=mask(s.rotate_ccw(chars[code]))
            if value not in self.font:self.font.append(value)
        for code in (43,44):
            value=mask(s.rotate_ccw(chars[code]))
            if value not in self.font:self.font.append(value)
        text_codes=set(range(41))|set(range(42,47))
        paths=[(name,args.tiled_dir/p.MAP_FILES[name]) for name in p.MAP_NAMES]+[('gameplay',args.gameplay_map)]
        for name,path in paths:
            if name=='gameplay':
                root=ET.parse(path).getroot();flat=[0]*960;sources=['']*960
                for layer in root.findall('layer'):
                    if layer.get('visible','1')=='0':continue
                    for i,gid in enumerate(s.parse_csv(layer.find('data'),layer.get('name',''))):
                        if gid&p.GID_MASK:flat[i]=gid;sources[i]=layer.get('name','')
            else:root,flat,sources=p.flatten_map(path)
            for i,gid in enumerate(flat):
                code=p.raw_char_code(root,path,gid&p.GID_MASK)
                if code not in text_codes:continue
                x,y=i%40,i//40
                rows=s.transform(s.rotate_ccw(chars[code]),bool(gid&p.FLIP_H),bool(gid&p.FLIP_V))
                value=mask(rows)
                if value not in self.font:self.font.append(value)
                if name=='gameplay':
                    if x<8 and y<9:colour=(1,2,3)[y//3] if y%3!=1 or x==0 else 7
                    elif (x,y) in self.gameplay_hud_colours:colour=self.gameplay_hud_colours[(x,y)]
                    elif code==42:colour=self.colours['fields']['bonus']
                    elif x>=32:colour={1:8,2:8,4:1,5:1,7:6,8:6,10:3,11:3,12:5}.get(y,0)
                    else:raise ValueError(('unexpected gameplay text',x,y))
                else:
                    pens=p.presentation_pen_map(name,x,y,sources[i],code,False,self.colours,self.hud_layout)
                    colours={pens[v] for row in rows for v in row if v}
                    if len(colours)!=1:raise ValueError(('text is not monochrome',name,x,y))
                    colour=colours.pop()
                    if sources[i]=='CoCo Side HUD' and (x,y) in self.p2_hud_cells:
                        colour=0
                self.records.append(dict(screen=name,x=x,y=y,code=code,glyph=self.font.index(value),colour=colour,mask=value.hex()))
                if ((name == 'gameplay' or sources[i] == 'CoCo Side HUD')
                        and (x,y) in self.p2_hud_cells):
                    self.hidden_p2_record_indices.add(len(self.records) - 1)
        # Compile the registered native heart raster through the existing
        # monochrome descriptor path so name field roles apply to its pixels.
        # Raw code41 text translation remains blank. Keep blank last: the
        # compact PART helper derives its blank index from the font length.
        heart_mask=mask(s.rotate_ccw(chars[41]))
        if heart_mask not in self.font:self.font.append(heart_mask)
        # Runtime-only ORCH-90 dash; keep the compact PART blank glyph last.
        self.menu_dash = bytes((0, 0, 0, 0x7E, 0, 0, 0, 0))
        if self.menu_dash not in self.font:self.font.append(self.menu_dash)
        self.skull_mask = bytes((0x3C, 0x7E, 0xFF, 0xDB, 0xFF, 0x66, 0x24, 0))
        self.font.append(self.skull_mask)
        if bytes(8) not in self.font:self.font.append(bytes(8))
        self.blank_glyph=self.font.index(bytes(8))
        for record_index in self.hidden_p2_record_indices:
            record=self.records[record_index]
            record['glyph']=self.blank_glyph
            record['colour']=0
            record['mask']=bytes(8).hex()
        if len(self.font)>82:raise ValueError('shared font exceeds one-byte static encoding')
        self.cells={(r['screen'],r['y']*40+r['x']):r for r in self.records}
        self.overridden=apply_fixed_colour_runs(self.cells,self.colours['runs'])
        score_colours=p.high_score_field_colour_cells(args.tiled_dir/p.MAP_FILES['high-score'],self.colours)
        for (x,y),colour in score_colours.items():
            key=('high-score',y*40+x)
            if key not in self.cells:raise ValueError(('named score colour is not a text cell',key))
            if key in self.overridden:raise ValueError(('duplicate score colour ownership',key))
            self.cells[key]['colour']=colour
            self.overridden.add(key)
        equals=[r for r in self.records if r['screen']=='gameplay' and r['code']==42]
        if any(r['colour']!=self.colours['fields']['bonus'] for r in equals):
            raise ValueError(('gameplay equals colour conflicts with fields.bonus',
                              [r['colour'] for r in equals],self.colours['fields']['bonus']))
        contexts=int(any(self.colours['fields'][k]!=6 for k in ('instruction_points','ranking','name','game_over_score')))
        (args.output.parent/'ladybug_text_colours.inc').write_text(''.join(f'TEXT_{k.upper()} equ {v}\n' for k,v in self.colours['fields'].items())+f'TEXT_CONTEXT_COLOURS equ {contexts}\n')

    def separate_static(self,maps,tiles,tile_ids):
        self.visual_maps=[list(m) for m in maps];self.visual_tiles=list(tiles)
        blank=self.p.register_tile(bytes(32),tiles,tile_ids)
        return [[blank if (name,i) in self.cells else v for i,v in enumerate(mapping)] for name,mapping in zip(self.p.MAP_NAMES,maps)]

    def gameplay(self):
        a=self.args
        mapping,tiles,states,diagonals,backgrounds,*_=s.compile_screen(a.gameplay_map,a.gameplay_maze,a.gameplay_chars,a.gameplay_sprites)
        cells={i:r for (screen,i),r in self.cells.items() if screen=='gameplay'}
        protected={t for i,t in enumerate(mapping) if i not in cells}
        for groups in (states,diagonals):
            for group in groups:
                for record in group:protected.add(record[2])
        for group in backgrounds:protected.update(group)
        removed={mapping[i] for i in cells}-protected
        kept=[i for i in range(len(tiles)) if i not in removed];descriptors=[];newmap=[]
        for i,t in enumerate(mapping):
            if i in cells:
                r=cells[i];d=(r['glyph'],r['colour'])
                if d not in descriptors:descriptors.append(d)
                newmap.append(len(kept)+descriptors.index(d))
            else:newmap.append(kept.index(t))
        if max(newmap)>255:raise ValueError('gameplay typed map exceeds byte namespace')
        path=a.output.parent/'ladybug_screen.inc';text=path.read_text()
        def replace(label,end,body):
            nonlocal text
            start=text.index('\n'+label+'\n');stop=text.index('\n'+end+'\n',start)
            text=text[:start]+body+text[stop:]
        replace('screen_map','screen_tiles',emit('screen_map',newmap))
        replace('screen_tiles','gate_state_tiles',emit('screen_tiles',b''.join(tiles[i] for i in kept)))
        replace('hud_digit_tiles','object_masks','')
        for label,end,stride in [('gate_state_tiles','gate_diagonal_tiles',3),('gate_diagonal_tiles','gate_background_index',3),('gate_background_tiles','gate_redraw_neighbors',1)]:
            start=text.index('\n'+label+'\n');stop=text.index('\n'+end+'\n',start)
            values=[int(v,16) for line in text[start:stop].splitlines() if 'fcb' in line for v in re.findall(r'\$([0-9A-Fa-f]{2})',line.split(';')[0])]
            for i in range(stride-1,len(values),stride):values[i]=kept.index(values[i])
            replace(label,end,emit(label,values))
        for key in ('MAZE_CLEAN_TILE','MAZE_DOT_TILE'):
            text=re.sub(r'('+key+r'\s+equ\s+)(\d+)',lambda m:m[1]+str(kept.index(int(m[2]))),text)
        text=re.sub(r'(SCREEN_TILE_COUNT\s+equ\s+)\d+',lambda m:m[1]+str(len(kept)),text)
        path.write_text(text)
        hud=bytearray(64)
        for i,r in cells.items():
            if r['x']<8 and r['y']<8:hud[r['y']*8+r['x']]=r['glyph']
        lut=bytes(v for c in range(16) for n in range(16) for v in (((c if n&8 else 0)<<4)|(c if n&4 else 0),((c if n&2 else 0)<<4)|(c if n&1 else 0)))
        return emit('font',b''.join(self.font))+emit('colour_lut',lut)+emit('hud_glyph_cells',hud)+emit('gameplay_descriptors',bytes(v for d in descriptors for v in d)),len(kept)

    def finish(self,manifest,tiles,cold,instruction_source):
        graphics=sorted({self.visual_tiles[t] for name,mapping in zip(self.p.MAP_NAMES,self.visual_maps) for i,t in enumerate(mapping) if (name,i) not in self.cells})
        multiplier_x_ids = {
            ids[0] for ids in manifest['instruction_choreography']['multiplier_tile_ids'].values()
        }
        multiplier_x_tiles = {tiles[ident] for ident in multiplier_x_ids}
        if len(multiplier_x_tiles) != 1:
            raise ValueError('instruction multiplier x must share one source graphic')
        multiplier_x_tile = next(iter(multiplier_x_tiles))
        multiplier_colour = self.colours['fields']['instruction_multiplier']
        source_colours = {
            value for byte in multiplier_x_tile for value in (byte >> 4, byte & 15)
        } - {0}
        if source_colours != {multiplier_colour}:
            raise ValueError('instruction multiplier x must use the configured active colour')
        inactive_colour = self.colours['fields']['instruction_multiplier_inactive']
        inactive_multiplier_x_tile = bytes(
            ((inactive_colour if byte >> 4 else 0) << 4) |
            (inactive_colour if byte & 15 else 0)
            for byte in multiplier_x_tile
        )
        if inactive_multiplier_x_tile in graphics:
            inactive_x_graphic = graphics.index(inactive_multiplier_x_tile)
        else:
            inactive_x_graphic = len(graphics)
            graphics.append(inactive_multiplier_x_tile)
        static_count=len(graphics)
        if static_count>174:raise ValueError('static graphics exceed text threshold174')
        descriptors=[]
        for tile in tiles:
            colours={v for byte in tile for v in (byte>>4,byte&15)}-{0}
            mask=bytes(sum(bool(tile[row*4+x//2]>>(4 if x%2==0 else 0)&15)<<(7-x) for x in range(8)) for row in range(8))
            if len(colours)==1 and mask in self.font:descriptors.append((self.font.index(mask),colours.pop()))
            else:
                if tile not in graphics:graphics.append(tile)
                descriptors.append((graphics.index(tile),0))
        for ids in manifest['instruction_choreography']['value_tile_ids'].values():
            for ident in ids:descriptors[ident]=(descriptors[ident][0],self.colours['fields']['instruction_points'])
        for event in manifest['instruction_choreography']['events']:
            if not event['hud_destination']:continue
            field='instruction_extra' if event['index']<5 else 'instruction_special' if event['index']<12 else 'instruction_multiplier'
            for key in ('hud_tile_id','hud_tile_2_id'):
                ident=event[key]
                if ident and descriptors[ident][1]:
                    descriptors[ident]=(descriptors[ident][0],self.colours['fields'][field])
        for ids in manifest['instruction_choreography']['multiplier_tile_ids'].values():
            for ident in ids:
                if descriptors[ident][1]:descriptors[ident]=(descriptors[ident][0],self.colours['fields']['instruction_multiplier'])
        x_descriptors={descriptors[ids[0]] for ids in manifest['instruction_choreography']['multiplier_tile_ids'].values()}
        if len(x_descriptors)!=1 or next(iter(x_descriptors))[1]!=0:
            raise ValueError('instruction multiplier x must select one native graphic')
        x_graphic=next(iter(x_descriptors))[0]
        if not 0<=x_graphic<min(len(graphics),174):
            raise ValueError('instruction multiplier x exceeds native dispatch range')
        if not 0<=inactive_x_graphic<min(len(graphics),174):
            raise ValueError('inactive instruction multiplier x exceeds native dispatch range')
        if len(graphics)>224 or len(descriptors)>256:raise ValueError('shared graphic/descriptor capacity exceeded')
        streams=[]
        for name,mapping in zip(self.p.MAP_NAMES,self.visual_maps):
            items=[]
            for i,t in enumerate(mapping):
                # Repaint the perimeter from the map while retaining the live side HUD.
                if name=='game-over' and not 8<=i%40<=31:
                    items.append((255,0))
                    continue
                r=self.cells.get((name,i))
                visible_text=r and (any(self.visual_tiles[t]) or (name,i) in self.overridden and r['colour'] and any(self.font[r['glyph']]))
                items.append((174+r['glyph'],r['colour']) if visible_text else (graphics.index(self.visual_tiles[t]),))
            out=bytearray();i=0
            while i<len(items):
                n=1
                while i+n<len(items) and items[i+n]==items[i] and n<255:n+=1
                out.extend((n,*items[i]));i+=n
            streams.append(out)
        inst=manifest['instruction_choreography'];names=manifest['high_score_name_entry']
        old=inst['event_table_offset'];payload=bytearray(b''.join(graphics));offsets=[]
        for stream in streams:offsets.append(len(payload));payload.extend(stream)
        # Preserve all auxiliary records in their existing second-page owner.
        if len(payload)<8192:payload.extend(bytes(8192-len(payload)))
        delta=len(payload)-old;payload.extend(cold[old:])
        for offset,count,stride,field in [(inst['colour_pointer_offset'],len(inst['colour_stream_offsets']),2,0),(inst['death_pointer_offset'],len(inst['death_stream_offsets']),2,0),(names['timer_table_offset'],names['timer_box_count'],4,2)]:
            for i in range(count):
                at=offset+delta+i*stride+field;v=int.from_bytes(payload[at:at+2],'big');payload[at:at+2]=(v+delta).to_bytes(2,'big')
        grouped=[]
        for index,offset in enumerate(inst['colour_stream_offsets']):
            ptr=offset+delta;count=payload[ptr];ptr+=1
            destination=(inst['events'][index]['target_destination'] if index<15
                         else self.p.framebuffer_destination(self.p.INSTRUCTION_PERSISTENT_X_ROOT))
            groups={1:[],2:[],3:[]}
            for _ in range(count):
                step=payload[ptr];ptr+=1
                if step==255:step=int.from_bytes(payload[ptr:ptr+2],'big');ptr+=2
                destination+=step;selector=payload[ptr];ptr+=1;groups[selector].append(destination)
            start=len(payload)
            for selector in (1,2,3):
                payload.append(len(groups[selector]))
                for address in groups[selector]:payload.extend(address.to_bytes(2,'big'))
            at=inst['colour_pointer_offset']+delta+index*2;payload[at:at+2]=start.to_bytes(2,'big');grouped.append(start)
        if len(payload)>16384:raise ValueError(('shared cold capacity',len(payload)))
        inc=self.args.include_output.read_text()
        symbols=['PRESENTATION_INSTRUCTION_EVENT_OFFSET','PRESENTATION_INSTRUCTION_COLOUR_POINTERS','PRESENTATION_INSTRUCTION_CUCUMBER_STREAM','PRESENTATION_INSTRUCTION_DEATH_POINTERS','PRESENTATION_NAME_ENTRY_CURSOR_OFFSET','PRESENTATION_DEMO_ROUTE_OFFSET','PRESENTATION_NAME_ENTRY_TIMER_TABLE','PRESENTATION_NAME_ENTRY_EDGE_MASK_TABLE','PRESENTATION_NAME_ENTRY_FULL_EDGE_MASK_TABLE','PRESENTATION_NAME_ENTRY_ACTION_TABLE']
        for symbol in symbols:
            inc,n=re.subn(r'('+symbol+r' equ \$)([0-9A-F]+)',lambda m:m[1]+f'{int(m[2],16)+delta:04X}',inc)
            if n!=1:raise ValueError(('missing cold symbol',symbol))
        inc+='\nSHARED_TEXT_BASE equ 174\n'
        inc=re.sub(r'(PRESENTATION_COLD_SIZE equ )\d+',lambda m:m[1]+str(len(payload)),inc)
        for i,(offset,stream) in enumerate(zip(offsets,streams)):
            inc=re.sub(rf'(PRESENTATION_MAP_STREAM_{i} equ )\$[0-9A-F]+',lambda m:m[1]+f'${offset:04X}',inc)
            inc=re.sub(rf'(PRESENTATION_MAP_STREAM_{i}_BYTES equ )\d+',lambda m:m[1]+str(len(stream)),inc)
        self.args.include_output.write_text(inc)
        timer_start=names['timer_table_offset']+delta
        self.args.timer_record_output.write_text(emit('',payload[timer_start:timer_start+names['timer_box_count']*4]))
        asset_data,gameplay_count=self.gameplay()
        asset_data+=emit('dynamic_descriptors',bytes(v for d in descriptors for v in d))
        life_positions=bytes(value for index in range(1,13)
                             for value in self.hud_layout[f'LIFE_{index:02d}']['cell'])
        asset_data+=emit('hud_life_marker_positions',life_positions)
# @audit-producer {"id": "text-graphic", "function": "finish", "class": "SharedText", "symbols": ["PRESENTATION_MULTIPLIER_X_GRAPHIC", "PRESENTATION_MULTIPLIER_X_INACTIVE_GRAPHIC"]}
        asset_data+=f'PRESENTATION_MULTIPLIER_X_GRAPHIC equ {x_graphic}\n'
        asset_data+=f'PRESENTATION_MULTIPLIER_X_INACTIVE_GRAPHIC equ {inactive_x_graphic}\n'
        (self.args.output.parent/'ladybug_shared_text.inc').write_text(asset_data)
        chars=s.load_chars(self.args.chars)
        translation=[]
        for code in range(45):
            mask=bytes(8) if 36<=code<=42 else bytes(sum(bool(v)<<(7-x) for x,v in enumerate(row)) for row in s.rotate_ccw(chars[code]))
            translation.append(self.font.index(mask))
        translation.append(self.font.index(self.menu_dash))  # runtime code 45
        (self.args.output.parent/'ladybug_stage_glyphs.inc').write_text(emit('stage_source_glyphs',translation))
        (self.args.output.parent/'ladybug_skull_glyph.inc').write_text(
            f'SKULL_HUD_GLYPH equ {self.font.index(self.skull_mask)}\n'
            f'SKULL_HUD_BLANK equ {self.blank_glyph}\n')
        stage=self.args.output.parent/'ladybug_stage_panel.inc'
        stage.write_text(stage.read_text().split('\nstage_panel_font\n')[0]+'\n')
        self.args.output.write_bytes(payload)
        manifest['map_stream_offsets']=offsets
        manifest['shared_text']=dict(font_count=len(self.font),font_bytes=len(self.font)*8,graphics=len(graphics),static_graphics=static_count,gameplay_graphics=gameplay_count,descriptors=len(descriptors),text_base=174,cold_delta=delta,grouped_colour_offsets=grouped,coverage=self.records)
        manifest['cold_payload']=dict(bytes=len(payload),sha256=hashlib.sha256(payload).hexdigest())
        manifest['map_stream_bytes']=[len(x) for x in streams]
        manifest['map_stream_total_bytes']=sum(map(len,streams))
        manifest['shared_text']['colour_configuration']=self.colours
        legacy_keys=('tile_atlas_compressed_bytes','tile_atlas_expanded_bytes','cold_only_tile_count','gameplay_tile_base','gameplay_lookup_offset','gameplay_lookup_bytes','gameplay_tile_count','static_frame_sha256')
        manifest['native_intermediate']={key:manifest.pop(key) for key in legacy_keys}
        manifest.update(tile_atlas_compressed_bytes=len(graphics)*32,tile_atlas_expanded_bytes=len(graphics)*32,cold_only_tile_count=len(graphics),gameplay_tile_count=gameplay_count)
        manifest['shared_text']['descriptor_count']=len(descriptors)
        manifest['shared_text']['encoding']='Static RLE: count, graphic ID below174; or count,174+glyph,colour. Dynamic IDs index typed descriptors; colour0 selects graphics.'
        for obj in (inst,names):
            for key,value in list(obj.items()):
                if key.endswith('_offset') and isinstance(value,int):obj[key]=value+delta
                elif key.endswith('_offsets') and isinstance(value,list):obj[key]=[v+delta for v in value]
        inst['reference_colour_stream_offsets']=inst['colour_stream_offsets']
        inst['colour_stream_offsets']=grouped
        manifest['demo_route']['cold_offset']+=delta
        manifest['shared_static_frame_sha256']=[]
        manifest['static_frame_sha256']=[]
        for name,mapping in zip(self.p.MAP_NAMES,self.visual_maps):
            frame=bytearray(self.p.title_framebuffer(mapping,self.visual_tiles))
            for (screen,cell),record in self.cells.items():
                if screen!=name:continue
                if not any(self.visual_tiles[mapping[cell]]) and (screen,cell) not in self.overridden:continue
                for row,bits in enumerate(bytes.fromhex(record['mask'])):
                    at=cell//40*1280+cell%40*4+row*160;c=record['colour']
                    frame[at:at+4]=bytes((c if bits&(128>>(j*2)) else 0)*16+(c if bits&(64>>(j*2)) else 0) for j in range(4))
            manifest['shared_static_frame_sha256'].append(hashlib.sha256(frame).hexdigest())
            if name=='instructions':self.p.blend_native_surface(frame,instruction_source['cucumber_destination'],instruction_source['cucumber_native'])
            manifest['static_frame_sha256'].append(hashlib.sha256(frame).hexdigest())
        # Extract the authored attract menu rows for colour-only selection.
        menu_lines=[]
        path=self.args.tiled_dir/self.p.MAP_FILES['attract']
        root=ET.parse(path).getroot()
        layer=root.find("layer[@name='Attract Title and Prompts']")
        if layer is None:raise ValueError((path,'missing Attract Title and Prompts'))
        cells=self.p.parse_csv(layer.find('data'),layer.get('name'))
        specs=((15,13,26,'1 PLAYER START'),(17,13,26,'2 PLAYER START'),
               (19,13,19,'OPTIONS'),(21,13,19,'CREDITS'))
        attract_rows=[]
        for row,lo,hi,label in specs:
            row_gids=cells[row*40:(row+1)*40]
            raw=[self.p.raw_char_code(root,path,gid&self.p.GID_MASK) for gid in row_gids]
            codes=[c if 0<=c<=35 else 36 for c in raw]
            expected=[36 if char==' ' else int(char) if char.isdigit() else ord(char)-55
                      for char in label]
            matches=[col for col in range(41-len(expected)) if codes[col:col+len(expected)]==expected]
            if (hi-lo+1!=len(expected) or codes[lo:hi+1]!=expected or matches!=[lo]):
                raise ValueError((path,'authored attract menu span mismatch',row,lo,hi,label,matches))
            attract_rows.append((row,lo,expected))
        menu_lines.append('menu_attract_rows')
        for row,lo,codes in attract_rows:
            menu_lines.append('        fdb $%04X'%self.p.framebuffer_destination((lo,row)))
            menu_lines.append('        fcb '+','.join(str(code) for code in [len(codes),*codes]))
        # The authored selector pairs bound the preview values. Runtime always
        # repaints the complete eight-cell field, including unused leading cells.
        path=self.args.tiled_dir/self.p.MAP_FILES['options']
        root=ET.parse(path).getroot()
        layer=next(l for l in root.findall('layer') if l.get('name')=='Selected Option')
        cells=s.parse_csv(layer.find('data'),'Selected Option')
        pairs=[]
        for row in range(24):
            anchors=[(col,gid) for col,gid in enumerate(cells[row*40:(row+1)*40]) if gid]
            if anchors:
                assert [self.p.raw_char_code(root,path,gid) for _,gid in anchors]==[43,44],('options',row,anchors)
                pairs.append((row,*(col for col,_ in anchors)))
        assert [(left,right) for _,left,right in pairs]==[(24,31),(28,31),(27,31),(28,31),(24,31)],('options',pairs)
        destinations=[self.p.framebuffer_destination((24,row)) for row,_,_ in pairs]
        assert [right-left for left,right in zip(destinations,destinations[1:])]==[2560]*4,('options destinations',destinations)
        menu_lines.append('menu_options_fields equ $%04X'%destinations[0])
        menu_lines.append('menu_difficulty_values')
        for value in ('ARCADE', 'EASY', 'DROP'):
            codes = [ord(char) - 55 for char in reversed(value)]
            menu_lines.append('        fcb '+','.join(map(str, codes)))
        menu_lines.append('menu_bonus_off_value')
        menu_lines.append('        fcb 15,15,24')
        root,flat,_=self.p.flatten_map(path)
        rows=[]
        found_options=[]
        option_labels=('DIFFICULTY', 'LIVES', 'BONUS LIFE', 'STARTING LEVEL', 'SKULLS', 'KEYBINDINGS', 'BACK')
        for row in range(24):
            codes=[self.p.raw_char_code(root,path,gid) for gid in flat[row*40:(row+1)*40]]
            label=''.join(chr(c+55) if c is not None and 10<=c<=35 else ' ' for c in codes)
            for option in option_labels:
                lo=label.find(option)
                if lo>=0:
                    hi=lo+len(option)-1
                    rows.append((row,lo,hi,[c if 0<=c<=35 else 36 for c in codes[lo:hi+1]]))
                    found_options.append(option)
                    break
        assert tuple(found_options)==option_labels,('options',found_options)
        assert [(row,lo) for row,lo,_,_ in rows]==[(6,9),(8,9),(10,9),(12,9),(14,9),(16,9),(20,18)]
        assert [row for row,_,_ in pairs]==[row for row,_,_,_ in rows[:5]],('options',pairs,rows)
        menu_lines.append('menu_option_rows')
        for row,lo,hi,codes in rows:
            menu_lines.append('        fdb $%04X'%self.p.framebuffer_destination((lo,row)))
            menu_lines.append(f'        fcb {len(codes)}')
            if row==20:
                menu_lines.append('menu_back_glyphs')
            menu_lines.append('        fcb '+','.join(map(str,codes)))
        path=self.args.tiled_dir/self.p.MAP_FILES['credits']
        root,flat,_=self.p.flatten_map(path)
        back=[]
        for row in range(24):
            codes=[self.p.raw_char_code(root,path,gid) for gid in flat[row*40:(row+1)*40]]
            for col in range(37):
                if codes[col:col+4]==[11,10,12,20]:back.append((row,col))
        assert len(back)==1,back
        row,col=back[0]
        menu_lines.append('menu_credit_back equ $%04X'%self.p.framebuffer_destination((col,row)))
        (self.args.output.parent/'ladybug_menu_records.inc').write_text('\n'.join(menu_lines)+'\n')
        keybindings = self.keybinding_records()
        manifest['menus']={'option_rows':[[row,lo,hi] for row,lo,hi,_ in rows], 'credit_back':[row,col],'selected_colour':10,'unselected_colour':7, 'keybindings': keybindings}
        self.args.manifest_output.write_text(json.dumps(manifest,indent=2)+'\n')

    def keybinding_records(self):
        path = self.args.tiled_dir / self.p.MAP_FILES['keybind-options']
        root, cells, _ = self.p.flatten_map(path)
        guides = [layer for layer in root.findall('layer')
                  if layer.get('name') == 'Selected Option']
        if len(guides) != 1:
            raise ValueError(('keybinding guide layer count', len(guides)))
        guide = guides[0]
        guide_cells = self.p.parse_csv(guide.find('data'), 'Selected Option')
        expected_pairs = {6: (23, 32), 8: (21, 32), 10: (21, 32),
                          12: (20, 32), 14: (26, 32)}
        legacy_blank_cells = ({(col, 16) for col in range(30, 35)} |
                              {(col, 18) for col in range(29, 35)})
        expected_nonzero = {
            (left, row) for row, (left, _) in expected_pairs.items()
        } | {
            (right, row) for row, (_, right) in expected_pairs.items()
        } | legacy_blank_cells
        actual_nonzero = set()
        pairs = []
        for row in range(24):
            row_cells = guide_cells[row * 40:(row + 1) * 40]
            markers = []
            for col, gid in enumerate(row_cells):
                if not gid:
                    continue
                cell = (col, row)
                actual_nonzero.add(cell)
                code = self.p.raw_char_code(root, path, gid & self.p.GID_MASK)
                if cell in legacy_blank_cells:
                    if (gid & self.p.GID_MASK) != 8 or code != 255:
                        raise ValueError(('keybinding legacy guide blank changed', cell, gid, code))
                    continue
                if code not in (43, 44):
                    raise ValueError(('unexpected keybinding guide glyph', cell, gid, code))
                markers.append((col, code))
            if markers:
                expected = expected_pairs.get(row)
                if expected is None or markers != [(expected[0], 43), (expected[1], 44)]:
                    raise ValueError(('keybinding parentheses guide', row, markers, expected))
                pairs.append((row, expected[0], expected[1]))
        if actual_nonzero != expected_nonzero:
            raise ValueError(('keybinding guide cell contract',
                              sorted(expected_nonzero - actual_nonzero),
                              sorted(actual_nonzero - expected_nonzero)))
        if [row for row, _, _ in pairs] != list(expected_pairs):
            raise ValueError(('expected five keybinding guide pairs', pairs))
        action_rows = [row for row, _, _ in pairs]
        back_rows = []
        for row in range(24):
            codes = [self.p.raw_char_code(root, path, gid & self.p.GID_MASK)
                     for gid in cells[row * 40:(row + 1) * 40]]
            if any(codes[col:col + 4] == [11, 10, 12, 20] for col in range(37)):
                back_rows.append(row)
        if back_rows != [20]:
            raise ValueError(('keybinding BACK row', back_rows))
        lines = ['key_label_records']
        for row in action_rows + back_rows:
            end = 23 if row in back_rows else 18
            codes = [self.p.raw_char_code(root, path, gid & self.p.GID_MASK)
                     for gid in cells[row * 40:row * 40 + end]]
            cols = [i for i, value in enumerate(codes)
                    if value is not None and 0 <= value <= 35]
            lo, hi = min(cols), max(cols)
            glyphs = [value if value is not None and 0 <= value <= 35 else 36
                      for value in codes[lo:hi + 1]]
            lines += ['        fdb $%04X' % self.p.framebuffer_destination((lo, row)),
                      '        fcb ' + ','.join(str(value) for value in [len(glyphs), *glyphs])]
        lines += ['key_value_destinations'] + [
            '        fdb $%04X' % self.p.framebuffer_destination((19, row))
            for row in action_rows
        ]
        names = ['AT', 'UP ARROW', 'DOWN ARROW', 'LEFT ARROW', 'RIGHT ARROW', 'SPACE',
                 'COLON', 'SEMICOLON', 'COMMA', 'MINUS', 'PERIOD', 'SLASH', 'ENTER',
                 'CLEAR', 'BREAK', 'ALT', 'CONTROL', 'F1', 'F2', 'SHIFT']
        lines += ['key_names'] + ['        fdb key_name_' + str(i) for i in range(len(names))]
        for i, name in enumerate(names):
            glyphs = [int(char) if char.isdigit() else ord(char) - 55 if char != ' ' else 36
                      for char in name]
            lines += ['key_name_' + str(i),
                      '        fcb ' + ','.join(str(value) for value in [len(name), *glyphs])]
        raw = []
        for col in range(8):
            for row in range(8):
                if row < 3: code = 36 if col == 0 and row == 0 else row * 8 + col + 9
                elif row == 3: code = 33 + col if col < 3 else 36 + col - 2
                elif row == 4: code = col
                elif row == 5: code = 8 + col if col < 2 else 36 + col + 4
                elif row == 6: code = 36 + 12 + col
                else: code = 255
                raw.append(code)
        lines += ['key_name_codes', '        fcb ' + ','.join(map(str, raw))]
        (self.args.output.parent / 'ladybug_keybinding_records.inc').write_text('\n'.join(lines) + '\n')
        return {'action_rows': action_rows, 'editable_action_count': 5,
                'back_row': back_rows[0], 'value_bounds': [19, 32],
                'default_physical_keys': [27, 35, 43, 51, 59],
                'fixed_menu_enter_physical_key': 6,
                'legacy_blank_guide_cells': sorted(legacy_blank_cells),
                'maximum_name_width': 11}
