#!/usr/bin/env bash
# Appends a 3-second end card to an episode: the last frame, blurred and
# darkened, with a big headline and a smaller follow line underneath.
#
# Usage: tools/add_endcard.sh <input.mp4> <output.mp4> "<HEADLINE>" "<subline>" [voiceover.mp3]
# With a voiceover, the card lasts as long as the line plus a short tail.
# Example:
#   tools/add_endcard.sh ep11-x.mp4 out.mp4 "PART 12 TOMORROW" "Follow so you don't miss it"
set -euo pipefail

in="$1"; out="$2"; head="$3"; sub="$4"; vo="${5:-}"
font="${ENDCARD_FONT:-/usr/share/fonts/truetype/google-fonts/Poppins-Bold.ttf}"
dur=3
if [[ -n "$vo" ]]; then
  volen="$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$vo")"
  dur="$(echo "x=$volen + 0.5; if (x < 3) 3 else x" | bc)"
fi
# Shrink the headline for long text so it stays inside the 1080px frame.
hsize=$(( 1500 / ${#head} )); (( hsize > 96 )) && hsize=96

tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
printf '%s' "$head" > "$tmp/head.txt"
printf '%s' "$sub"  > "$tmp/sub.txt"

# Seek to just before the end to grab the final frame.
len="$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$in")"
ffmpeg -v error -y -ss "$(echo "$len - 0.1" | bc)" -i "$in" -frames:v 1 "$tmp/last.png"

ffmpeg -v error -y -i "$in" -loop 1 -t "$dur" -i "$tmp/last.png" \
  $( [[ -n "$vo" ]] && echo "-i $vo" || echo "-f lavfi -t $dur -i anullsrc=r=48000:cl=stereo" ) \
  -filter_complex "
    [1:v]scale=1080:1920,gblur=sigma=30,eq=brightness=-0.25,
      drawtext=fontfile=$font:textfile=$tmp/head.txt:fontsize=$hsize:fontcolor=white:
        borderw=8:bordercolor=black:x=(w-tw)/2:y=(h/2)-150,
      drawtext=fontfile=$font:textfile=$tmp/sub.txt:fontsize=60:fontcolor=#FFE14D:
        borderw=6:bordercolor=black:x=(w-tw)/2:y=(h/2)+20,
      fade=t=in:st=0:d=0.3,fps=30,format=yuv420p,setsar=1[card];
    [0:v]fps=30,format=yuv420p,setsar=1[main];
    [0:a]aresample=48000,aformat=channel_layouts=stereo[ma];
    [2:a]aresample=48000,aformat=channel_layouts=stereo,apad,atrim=0:$dur[ca];
    [main][ma][card][ca]concat=n=2:v=1:a=1[v][a]" \
  -map "[v]" -map "[a]" -c:v libx264 -preset veryfast -crf 20 -c:a aac -b:a 192k \
  -movflags +faststart "$out"
