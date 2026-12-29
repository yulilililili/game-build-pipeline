#!/bin/bash
UNITY="E:/unity/unity i/2022.3.59f1c1/Editor/unity.exe"
PROJECT="E:/unity/unity r/My project"
OUTPUT="E:/unity-builds/game.exe"
LOG="E:/unity-builds/build.log"
OUTPUT_LOG="$1"
MARKER="$1/MARKER/.last_unity_build"
CHANGED="$1/MARKER/change.txt"

mkdir -p "E:/unity-builds/"
if [ -f "$MARKER" ]; then
  "D:/Git/usr/bin/find.exe" "$PROJECT/Assets" "$PROJECT/ProjectSettings" "$PROJECT/Packages" -newer "$MARKER" > "$CHANGED"
  if [ ! -s "$CHANGED" ]; then
    echo "My project 无变化，跳过本次出包"
    exit 0
  fi
fi  
echo "项目路径:${PROJECT}"
echo "输出路径:${OUTPUT}"

"${UNITY}" -batchmode -quit -projectPath "${PROJECT}" -buildWindows64Player "${OUTPUT}" -logFile "${LOG}"
RESULT=$?
if [ $RESULT -eq 0 ];then
touch $MARKER
fi
echo "退出码:$RESULT"
exit $RESULT