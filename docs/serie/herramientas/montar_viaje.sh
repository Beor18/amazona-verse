#!/bin/bash
set -e; cd "$(dirname "$0")"; S=/home/user/av/assets/audio/sfx
V="scale=1080:1920:force_original_aspect_ratio=increase,crop=1080:1920,fps=24,setsar=1,format=yuv420p"
A1=${A1:-4.75}; T0=${T0:-0.3}; T1=${T1:-2.9}; C1=${C1:-5.0}
LA=$(python3 -c "print(round($A1*24)/24)"); LT=$(python3 -c "print(round(($T1-$T0)*24)/24)"); LC=$(python3 -c "print(round($C1*24)/24)")
c(){ ffmpeg -v error -y -ss $2 -i $1.mp4 -t $3 -vf "$V" -c:v libx264 -crf 16 -preset fast -an c_$1.mp4; }
c A 0 $LA & c k3 $T0 $LT & c C 0 $LC & wait
printf "file c_A.mp4\nfile c_k3.mp4\nfile c_C.mp4\n" > l2.txt; ffmpeg -v error -y -f concat -safe 0 -i l2.txt -c copy v2.mp4
read T2 T3 TOT D2 D3 <<< $(python3 -c "a,b,c=$LA,$LT,$LC; print(a,a+b,a+b+c,int(a*1000),int((a+b)*1000))")
R=$(python3 -c "print($T3+0.65)"); DR=$(python3 -c "print(int(($T3+0.65)*1000))")
F="[1:a]atrim=0:$LA,asetpts=PTS-STARTPTS,loudnorm=I=-17:TP=-2:LRA=11,aresample=44100,afade=t=out:st=$(python3 -c "print($LA-0.05)"):d=0.05[a];"
F+="[2:a]atrim=$T0:$T1,asetpts=PTS-STARTPTS,loudnorm=I=-19:TP=-2:LRA=11,aresample=44100,afade=t=in:d=0.03,adelay=$D2:all=1[b];"
F+="[3:a]atrim=0:$LC,asetpts=PTS-STARTPTS,loudnorm=I=-15:TP=-1.5:LRA=11,aresample=44100,afade=t=in:d=0.03,adelay=$D3:all=1[c];"
F+="[5:a]adelay=$((D2-180)):all=1,volume=0.9[w];"
F+="[4:a]asplit=2[p][q];[p]atrim=0:$T3,asetpts=PTS-STARTPTS,afade=t=out:st=$(python3 -c "print($T3-0.06)"):d=0.06[m1];"
F+="[q]atrim=13.2:$(python3 -c "print(13.2+$TOT-$R)"),asetpts=PTS-STARTPTS,afade=t=out:st=$(python3 -c "print($TOT-$R-0.15)"):d=0.15,adelay=$DR:all=1[m2];[m1][m2]amix=inputs=2:normalize=0,volume=0.42[m];"
F+="[a][b][c][w][m]amix=inputs=5:normalize=0,alimiter=limit=0.87:level=false,apad,atrim=0:$TOT[o]"
ffmpeg -v error -y -i v2.mp4 -i A.mp4 -i k3.mp4 -i C.mp4 -i plena1.mp3 -i $S/lanzar.mp3 -filter_complex "$F" -map 0:v -map "[o]" -c:v copy -c:a aac -b:a 192k -movflags +faststart "$1"; echo total $TOT cortes $T2 $T3
