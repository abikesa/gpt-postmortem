#!/usr/bin/env bash
set -e

echo "=== GitHub Pages Bootstrap (Vite / React) ==="

read -p "GitHub username: " GH_USER
read -p "Repository name: " GH_REPO
read -p "Make repository private? (y/N): " PRIVATE_INPUT
read -s -p "GitHub Personal Access Token: " GH_TOKEN
echo

if [[ "$PRIVATE_INPUT" =~ ^[Yy]$ ]]; then
  IS_PRIVATE="true"
  echo ">> PRIVATE repo"
else
  IS_PRIVATE="false"
  echo ">> PUBLIC repo"
fi

API="https://api.github.com"
REPO_API="$API/repos/$GH_USER/$GH_REPO"

# ---- ensure git repo ----
if [ ! -d .git ]; then
  echo ">> Initializing git"
  git init
  git checkout -B ukhona
fi

# ---- create repo if missing ----
curl -s -o /dev/null -w "%{http_code}" \
  -H "Authorization: token $GH_TOKEN" \
  "$REPO_API" | grep -q 200 || \
curl -s -X POST "$API/user/repos" \
  -H "Authorization: token $GH_TOKEN" \
  -H "Accept: application/vnd.github+json" \
  -d "{
    \"name\": \"$GH_REPO\",
    \"private\": $IS_PRIVATE
  }" >/dev/null

# ---- commit current contents ----
git add .
git commit -m "bootstrap: initial pages deploy" || true

# ---- remote ----
git remote remove origin 2>/dev/null || true
git remote add origin "https://$GH_USER:$GH_TOKEN@github.com/$GH_USER/$GH_REPO.git"

git push -f origin ukhona

# ---- enable Pages ----
curl -s -X POST "$REPO_API/pages" \
  -H "Authorization: token $GH_TOKEN" \
  -H "Accept: application/vnd.github+json" \
  -d "{
    \"source\": { \"branch\": \"ukhona\", \"path\": \"/\" }
  }" >/dev/null || true

echo
echo "======================================"
echo "PAGES URL:"
echo "https://$GH_USER.github.io/$GH_REPO/"
echo "======================================"