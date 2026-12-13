Public video files for CoreMemoryTales Instagram posts.

## New episode workflow

1. Add an end card before uploading:
   - Not the last episode in the run: `tools/add_endcard.sh epN-x.mp4 out.mp4 "PART N+1 TOMORROW" "Follow so you don't miss it" voiceover.mp3`
   - Last episode in the run: `tools/add_endcard.sh epN-x.mp4 out.mp4 "MORE EPISODES SOON" "Follow so you don't miss it" voiceover.mp3`
   - Voiceover: the narrator (ElevenLabs voice Noxpion) says the card's two lines, e.g. "Part ten tomorrow! Follow so you don't miss it!"
2. Replace the episode file with `out.mp4` and push to `main`.
3. Caption = the story prompt + one easy question viewers can answer in a comment, then the hashtag line (5 hashtags max, #inthistown last), for example:
   `In this town, every tooth you lose grants a wish 🦷✨ What would you wish for?`
4. Add the episode to `queue.md` (file, caption, tags). The daily task posts the next unposted entry automatically.
