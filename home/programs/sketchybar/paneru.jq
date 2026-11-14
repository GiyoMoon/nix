# Turns paneru's state document into sketchybar arguments, one per line.
#
# Inputs:
#   $state    `paneru query state --json`
#   $displays `sketchybar --query displays`
#   $memo     {ws: {native_id: number}, disp: {display_id: native_id}}
#   $max      number of dot items per display
#
# Output: the updated memo (JSON, first line), then the sketchybar arguments.
#
# Paneru only marks the virtual workspace of the focused display as active, so
# the memo remembers the last active workspace per native space and the last
# native space per display. Without a memo entry we guess from window frames:
# hidden virtual workspaces are parked (almost) off screen.

def overlap(f; r):
  ([0, ([f.x + f.width, r.x + r.w] | min) - ([f.x, r.x] | max)] | max)
  * ([0, ([f.y + f.height, r.y + r.h] | min) - ([f.y, r.y] | max)] | max);

def on_off: if . then "on" else "off" end;

$state.active as $a
| $state.virtual_workspaces as $rows
| ($rows | map(.native_workspace_id | tostring) | unique) as $nids
| def known: tostring as $k | any($nids[]; . == $k);

  $memo
  | if $a.native_workspace_id != null and $a.virtual_workspace_number != null
    then .ws[$a.native_workspace_id | tostring] = $a.virtual_workspace_number
    else . end
  | if $a.display_id != null and $a.native_workspace_id != null
    then .disp[$a.display_id | tostring] = $a.native_workspace_id
    else . end
  | .ws |= with_entries(select(.key | known))
  | .disp |= with_entries(select(.value | known))
  | . as $memo

  | [ $displays[]
      | .DirectDisplayID as $did
      | .["arrangement-id"] as $aid
      | .frame as $r

      | ( $memo.disp[$did | tostring]
          // ( [ $rows[] | .native_workspace_id as $n
                 | .windows[] | select(.display_id == $did and .frame != null)
                 | {n: $n, a: overlap(.frame; $r)} ]
               | group_by(.n) | map({n: .[0].n, a: (map(.a) | add)})
               | max_by(.a) | .n? ) ) as $nid

      | [ $rows[] | select(.native_workspace_id == $nid) ] as $ws

      | ( if $nid != null and $a.native_workspace_id == $nid and $a.virtual_workspace_number != null
          then $a.virtual_workspace_number
          else $memo.ws[$nid | tostring]
               // ( $ws
                    | map({n: .number,
                           a: ([.windows[] | select(.frame != null) | overlap(.frame; $r)] | max // 0)})
                    | max_by(.a) | .n? )
               // 1
          end ) as $cur

      # Paneru keeps gaps in its numbering when it reaps an empty workspace and
      # pads them with empty rows, so number by position among the workspaces
      # that have windows (plus the current one, which may be empty).
      | [ $ws[] | select((.windows | length > 0) or .number == $cur) | .number ] as $kept
      | ($kept | length) as $count
      | ((($kept | index($cur)) // 0) + 1) as $pos

      | [ $ws[] | select(.number == $cur) | .windows[] | select(.floating | not) ]
        | sort_by(.frame.x, .frame.y) as $wins
      | ($wins | length > 0) as $dots
      | ($count > 1) as $num

      # One bubble: [workspace number][dots]. The lead spacer pads the dots
      # when there is no number in front of them.
      | ["--set", "wm.ws.\($aid)", "drawing=\($num | on_off)", "label=\($pos)"]
        + ["--set", "wm.gap.\($aid)", "drawing=\($num or $dots | on_off)"]
        + ["--set", "wm.lead.\($aid)", "drawing=\($dots and ($num | not) | on_off)"]
        + ["--set", "wm.tail.\($aid)", "drawing=\($num or $dots | on_off)"]
        + ( [range(0; $max)]
            | map(. as $i | $wins[$i] as $w
                  | ["--set", "wm.dot.\($aid).\($i)"]
                    + if $w == null then ["drawing=off"]
                      elif $w.focused then ["drawing=on", "label.width=18", "background.color=0xffebdbb2"]
                      else ["drawing=on", "label.width=8", "background.color=0x59ebdbb2"]
                      end)
            | add )
    ] as $args

  | ($memo | tojson), ($args | add // [] | .[])
