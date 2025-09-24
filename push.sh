
SCRIPT_DIR="$(dirname "$0")"
cd "$SCRIPT_DIR"
echo "SCRIPT_DIR: $SCRIPT_DIR"

git add .
git commit -m "push by push.sh"
git push originSeek fork
git status
