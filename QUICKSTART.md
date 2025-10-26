# ⚡ Quick Start - Deploy in 5 Minutes

## Step 1: Supabase Setup (2 minutes)

1. Go to https://supabase.com → Create project
2. SQL Editor → Paste contents of `database-schema.sql` → Run
3. Storage → Create bucket: `documents` → Toggle Public: ON
4. Settings → API → Copy these two values:

```
Project URL: https://xxxxx.supabase.co
Anon key: eyJhbGciOiJI...  (very long string)
```

## Step 2: Update Credentials (1 minute)

Open these files and replace credentials:
- `upload.html` (line ~237)
- `reader.html` (line ~349)
- `dashboard.html` (line ~263)

Find and replace:
```javascript
const SUPA_URL  = 'https://YOUR_PROJECT.supabase.co';
const SUPA_ANON = 'YOUR_ANON_KEY_HERE';
```

## Step 3: Deploy to Vercel (2 minutes)

```bash
# Install Vercel CLI
npm i -g vercel

# In your project folder
vercel --prod
```

That's it! ✅

Your app will be live at: `https://your-project.vercel.app`

## File Structure (for git)
```
your-repo/
├── index.html           # ✅ Root landing page
├── upload.html          # ✅ Upload interface  
├── reader.html          # ✅ PDF reader
├── dashboard.html       # ✅ Analytics
├── database-schema.sql  # ✅ DB setup
├── README.md           # ✅ Full docs
└── vercel.json         # ✅ Config
```

## Test Checklist

- [ ] Visit root URL → See landing page
- [ ] Click "Upload Document" → See login
- [ ] Create account (any email/password)
- [ ] Upload a PDF → See progress bar
- [ ] Click dashboard → See your doc
- [ ] Click document → Opens reader
- [ ] Reader tracks pages → Check dashboard

## Common Issues

**"Upload failed"**
→ Check storage bucket is named `documents` and is public

**"Authentication error"**  
→ Double-check SUPA_URL and SUPA_ANON are correct

**"Page not found"**
→ Make sure all files are in root directory, not a subfolder

Need more help? See DEPLOYMENT.md for detailed guide!
