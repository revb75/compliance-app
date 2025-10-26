# 🚀 ComplianceReader - Deployment Guide

## Files Structure
```
/
├── index.html              # Landing page (root)
├── upload.html             # Document upload interface
├── reader.html             # PDF reader with tracking
├── dashboard.html          # Analytics dashboard
├── database-schema.sql     # Database setup script
├── README.md              # Full documentation
└── vercel.json            # Vercel configuration
```

## 🔧 Setup Steps

### 1. Configure Supabase

1. Go to [supabase.com](https://supabase.com) and create a new project
2. In SQL Editor, run the entire `database-schema.sql` file
3. Go to Storage → Create bucket named `documents` → Make it public
4. Go to Settings → API and copy:
   - Project URL
   - Anon/Public key

### 2. Update Your Files

Update the Supabase credentials in these 3 files:
- `upload.html` (line ~237)
- `reader.html` (line ~349)  
- `dashboard.html` (line ~263)

Replace:
```javascript
const SUPA_URL  = 'YOUR_SUPABASE_URL';
const SUPA_ANON = 'YOUR_SUPABASE_ANON_KEY';
```

### 3. Deploy to Vercel

#### Option A: Using Vercel CLI (Recommended)

```bash
# Install Vercel CLI
npm i -g vercel

# Navigate to your project directory
cd /path/to/your/compliancereader/files

# Deploy
vercel --prod
```

The CLI will:
- Detect it's a static site
- Upload all files
- Deploy to production
- Give you a URL like: `your-project.vercel.app`

#### Option B: Using Vercel Dashboard

1. Go to [vercel.com/new](https://vercel.com/new)
2. Import your Git repository (or drag & drop files)
3. Framework Preset: **Other** (or leave blank)
4. Root Directory: `.` (project root)
5. Click **Deploy**

### 4. Test Your Deployment

1. Visit `https://your-project.vercel.app`
2. You should see the landing page
3. Click "Upload Document" → Create account
4. Check Supabase Authentication to verify user created
5. Upload a test PDF
6. View analytics in dashboard

## 🔍 Troubleshooting

### "Failed to authenticate"
- Check that Supabase credentials are correct
- Verify the anon key is pasted correctly (it's very long)
- Check browser console for specific errors

### "Upload failed"
- Verify storage bucket named `documents` exists
- Make sure bucket is set to public
- Check file size (Supabase free tier: 50MB max)

### "Document not found"
- Check that slug in URL matches uploaded document
- Verify document was saved to database (check Supabase table editor)

### "Page not found" errors
- Make sure all HTML files are in the root directory
- Check that `vercel.json` is present
- Redeploy with `vercel --prod --force`

## 📝 Custom Domain (Optional)

1. In Vercel dashboard, go to your project
2. Settings → Domains
3. Add your custom domain
4. Update DNS records as instructed
5. Wait for SSL certificate (automatic)

## 🔐 Environment Variables (Future Enhancement)

For production, consider moving credentials to environment variables:

1. In Vercel dashboard → Settings → Environment Variables
2. Add:
   - `VITE_SUPABASE_URL`
   - `VITE_SUPABASE_ANON_KEY`
3. Update code to use `import.meta.env.VITE_SUPABASE_URL`

## ✅ Post-Deployment Checklist

- [ ] Landing page loads at root URL
- [ ] Upload page accessible at `/upload.html`
- [ ] Dashboard accessible at `/dashboard.html`
- [ ] Can create new user account
- [ ] Can upload PDF and see progress
- [ ] Can view uploaded document in reader
- [ ] Analytics tracked in dashboard
- [ ] All navigation links work

## 🎯 What's Next?

After successful deployment:

1. **Create test accounts** for your team
2. **Upload sample documents** to test functionality
3. **Review RLS policies** in Supabase for your security needs
4. **Set up monitoring** (Vercel Analytics, Sentry, etc.)
5. **Add custom branding** (colors, logo, domain)

---

Need help? Check the main README.md for detailed documentation!
