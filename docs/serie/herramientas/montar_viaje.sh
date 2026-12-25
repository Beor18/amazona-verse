#!/bin/bash
# montar.sh: arma el corto con las tomas k1..k5 y la plena
set -e; cd "$(dirname "$0")"; A=/home/user/av/assets/audio
V="scale=1080:1920:force_original_aspect_ratio=increase,crop=1080:1920,fps=24,setsar=1,format=yuv420p"; X="-c:v libx264 -crf 17 -preset fast -an"
c(){ ffmpeg -v error -y -ss $2 -i k$1.mp4 -t $3 -vf "$V" $X b$1.mp4; }
c 1 0 4 & c 2 ${S2:-0} 2.5 & c 3 ${S3:-0} 2.5 & c 4 ${S4:-0} 2.5 & c 5 0.5 3.5 & wait
printf "file b%s.mp4\n" 1 2 3 4 5 > lb.txt; ffmpeg -v error -y -f concat -safe 0 -i lb.txt -c copy vb.mp4
s(){ echo "[$1:a]atrim=$2:$(python3 -c "print($2+$3)"),asetpts=PTS-STARTPTS,afade=t=in:d=0.03,afade=t=out:st=$(python3 -c "print($3-0.08)"):d=0.08,volume=1.3,adelay=$4:all=1[s$1];"; }
F="$(s 1 0 4 0)$(s 2 ${S2:-0} 2.5 4000)$(s 3 ${S3:-0} 2.5 6500)$(s 4 ${S4:-0} 2.5 9000)$(s 5 0.5 3.5 11500)"
F+="[7:a]asplit=2[p][q];[p]adelay=3980:all=1,volume=0.8[p1];[q]adelay=6480:all=1,volume=0.8[p2];"
F+="[6:a]asplit=2[ma][mb];[ma]atrim=${M0:-0}:$(python3 -c "print(${M0:-0}+9)"),asetpts=PTS-STARTPTS,afade=t=out:st=8.9:d=0.1[m1];[mb]atrim=${M1:-9.6}:$(python3 -c "print(${M1:-9.6}+3.5)"),asetpts=PTS-STARTPTS,afade=t=out:st=3.4:d=0.1,adelay=11500:all=1[m2];[m1][m2]amix=inputs=2:normalize=0,volume=0.55[m];"
F+="[s1][s2][s3][s4][s5][p1][p2][m]amix=inputs=8:normalize=0,alimiter=limit=0.89,apad,atrim=0:15[a]"
ffmpeg -v error -y -i vb.mp4 -i k1.mp4 -i k2.mp4 -i k3.mp4 -i k4.mp4 -i k5.mp4 -i plena1.mp3 -i $A/sfx/encaje.mp3 -filter_complex "$F" -map 0:v -map "[a]" -c:v copy -c:a aac -b:a 192k -movflags +faststart "$1"
