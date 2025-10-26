# 📋 ComplianceReader

**Enterprise-grade document compliance tracking system with automatic OCR and real-time analytics.**

---

## 🎯 What Is This?

ComplianceReader is a B2B SaaS platform that solves a critical problem: **proving employees read important documents**.

Traditional "click to acknowledge" systems can't prove someone actually read a safety manual, employee handbook, or legal policy. ComplianceReader provides **legally defensible proof** with page-by-page tracking and time-stamped audit trails.

### Perfect For:
- 🏢 **HR Departments** - Employee handbooks, onboarding materials
- ⚠️ **Safety Teams** - OSHA compliance, safety manuals
- ⚖️ **Legal Teams** - Policy acknowledgments, training materials
- 🏥 **Healthcare** - HIPAA training, compliance docs
- 🏭 **Manufacturing** - Safety procedures, equipment manuals

---

## ✨ Features

### Core Features
- ✅ **PDF Upload & Storage** - Drag-and-drop PDF uploads to secure cloud storage
- ✅ **Automatic OCR** - Converts scanned documents to searchable text
- ✅ **Filemap System** - Tracks document structure (pages, word counts, text extraction)
- ✅ **Real-time Analytics** - Tracks every page view with timestamps
- ✅ **Compliance Reports** - Exportable CSV audit trails
- ✅ **Progress Tracking** - Visual progress rings and completion percentages
- ✅ **Multi-user Support** - Assign documents to specific employees

### Technical Features
- 🚀 **Fast Loading** - Progress bars and loaders on every async operation
- 📱 **Responsive Design** - Works on desktop, tablet, and mobile
- 🔒 **Secure Auth** - Supabase authentication with row-level security
- 💾 **Cloud Storage** - Scalable document storage
- 📊 **Analytics Dashboard** - Real-time stats and completion metrics

---

## 🏗️ Architecture

```
ComplianceReader/
├── compliance-upload.html      # Document upload interface (with OCR + loaders)
├── document-reader.html        # PDF viewer with analytics tracking
├── compliance-dashboard.html   # Analytics dashboard with reports
├── database-schema.sql         # Complete database setup script
└── README.md                   # This file
```

### Tech Stack
- **Frontend**: Vanilla JavaScript (ES6+), HTML5, CSS3
- **PDF Rendering**: PDF.js (Mozilla)
- **OCR Engine**: Tesseract.js
- **Backend**: Supabase (PostgreSQL + Storage + Auth)
- **Deployment**: Static hosting (Vercel, Netlify, etc.)

---

## 🚀 Quick Start

### 1. Set Up Supabase

1. Create a free account at [supabase.com](https://supabase.com)
2. Create a new project
3. Go to SQL Editor and run the entire `database-schema.sql` file
4. Go to Storage → Create bucket named `documents` → Make it public
5. Copy your project URL and anon key from Settings → API

### 2. Configure Your App

Update the Supabase credentials in all three HTML files:

```javascript
const SUPA_URL  = 'YOUR_SUPABASE_URL';
const SUPA_ANON = 'YOUR_SUPABASE_ANON_KEY';
```

### 3. Deploy

#### Option A: Local Development
```bash
# Serve files with any static server
python -m http.server 8000
# Open http://localhost:8000/compliance-upload.html
```

#### Option B: Vercel (Recommended)
```bash
npm i -g vercel
vercel --prod
```

#### Option C: Netlify
```bash
npm i -g netlify-cli
netlify deploy --prod --dir=.
```

### 4. Create Your First User

1. Go to your upload page
2. Enter email and password
3. Check Supabase → Authentication to see your new user
4. Upload a PDF to test!

---

## 📖 User Guide

### For Administrators

#### Upload a Document
1. Log in to `compliance-upload.html`
2. Select a PDF file
3. Enter a document ID (slug) like `safety-policy-2025`
4. Enter document title and category
5. Click "Upload & Process Document"
6. Wait for OCR and processing (shows real-time progress)
7. Document is now available to readers!

#### View Analytics
1. Open `compliance-dashboard.html`
2. See all uploaded documents
3. View completion rates, reader counts, page views
4. Click any document to see detailed stats
5. Export CSV reports for audits

### For Employees

#### Read a Document
1. Open reader link: `document-reader.html?doc=DOCUMENT_SLUG`
2. PDF loads with live analytics tracking
3. Navigate with buttons or arrow keys
4. Sidebar shows your progress in real-time
5. All page views are logged automatically

---

## 🔍 How It Works

### Upload Flow
```
1. User uploads PDF
   ↓
2. File stored in Supabase Storage (documents/slug/)
   ↓
3. PDF analyzed with PDF.js
   ↓
4. Each page checked for text
   ↓
5. Scanned pages processed with Tesseract OCR
   ↓
6. Filemap created (JSON structure with all pages)
   ↓
7. Metadata saved to database
   ↓
8. Document ready to read!
```

### Reading & Analytics Flow
```
1. User opens document reader
   ↓
2. PDF loaded and first page rendered
   ↓
3. Page view logged to database (page_analytics table)
   ↓
4. Timer starts tracking time on page
   ↓
5. User navigates → new page logged
   ↓
6. Progress tracked (pages read / total pages)
   ↓
7. All data available in dashboard instantly
```

### Filemap Structure
```json
{
  "pages": [
    {
      "pageNumber": 1,
      "text": "Full extracted text...",
      "wordCount": 342,
      "hasText": true
    }
  ],
  "meta": {
    "title": "Safety Policy 2025",
    "slug": "safety-policy-2025",
    "category": "Safety",
    "totalPages": 15,
    "fileName": "policy.pdf",
    "fileSize": 2458392,
    "uploadedAt": "2025-10-26T10:30:00Z"
  }
}
```

---

## 📊 Database Schema

### Tables

#### `documents`
Stores document metadata
- `slug` - Unique identifier
- `title` - Display name
- `category` - Document category
- `pdf_url` - Storage path
- `total_pages` - Page count
- `ocr_processed` - Whether OCR was run

#### `page_analytics`
Tracks every page view
- `user_id` - Who viewed
- `document_slug` - Which document
- `page_number` - Which page
- `viewed_at` - When viewed
- `time_spent_seconds` - How long

#### `document_assignments` (Optional)
Assigns docs to users
- `document_slug` - Document
- `assigned_to_user_id` - Employee
- `due_date` - Deadline
- `completion_percentage` - Progress

---

## 🎨 Customization

### Branding
Update colors in CSS:
```css
/* Primary gradient */
background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);

/* Change to your brand */
background: linear-gradient(135deg, #YOUR_COLOR_1, #YOUR_COLOR_2);
```

### Features to Add
- Email notifications when documents assigned
- Deadline reminders
- Bulk user upload (CSV import)
- Advanced reporting (charts, graphs)
- Document versioning
- Digital signatures
- Quiz questions per document
- Certificate generation on completion

---

## 💰 Pricing Model

### Suggested B2B Pricing
- **Starter**: $15/user/month - Up to 50 users
- **Professional**: $20/user/month - Up to 200 users
- **Enterprise**: $25/user/month - Unlimited users

### Revenue Example
- 1 company × 100 employees × $20/user = **$2,000/month**
- 10 companies (avg 75 employees) = **$15,000/month** = **$180K ARR**

### Pitch
"Stop hoping employees read policies. **Prove it.** 

With ComplianceReader, you get:
- ✅ Page-by-page tracking
- ✅ Time-stamped audit trails  
- ✅ Exportable compliance reports
- ✅ Legally defensible proof

One lawsuit avoided pays for years of ComplianceReader."

---

## 🐛 Troubleshooting

### PDF Won't Load
- Check CORS settings in Supabase Storage
- Verify bucket is public
- Check browser console for errors

### OCR is Slow
- OCR only runs on scanned pages (images)
- Text-based PDFs skip OCR automatically
- Large files take longer (show progress bar)

### Analytics Not Tracking
- Check row-level security policies
- Verify user is authenticated
- Check browser console for errors

### Upload Fails
- Check file size (Supabase free tier: 50MB max)
- Verify storage bucket exists
- Check browser console for errors

---

## 🔐 Security

### Authentication
- Uses Supabase Auth (industry standard)
- Email/password by default
- Easy to add OAuth (Google, Microsoft, etc.)

### Row-Level Security
- Users can only see their own documents
- Document owners can see analytics for their docs
- Employees can only see assigned documents

### Data Privacy
- All data encrypted at rest (Supabase)
- All connections use HTTPS
- No third-party analytics tracking

---

## 📈 Roadmap

### Phase 1: MVP (Current)
- ✅ PDF upload with OCR
- ✅ Real-time analytics tracking
- ✅ Basic dashboard
- ✅ Compliance reports

### Phase 2: Enhanced Features
- ⏳ Email notifications
- ⏳ Document assignments UI
- ⏳ Advanced reporting dashboard
- ⏳ CSV user import

### Phase 3: Enterprise
- ⏳ SSO integration
- ⏳ API for integrations
- ⏳ White-label branding
- ⏳ Advanced permissions

---

## 📧 Support & Contact

For questions, issues, or feature requests:
- **Email**: your-email@example.com
- **GitHub Issues**: [Your Repo]
- **Documentation**: [Your Docs]

---

## 📄 License

[Your License Here - e.g., MIT, Commercial, etc.]

---

## 🙏 Credits

Built with:
- [Supabase](https://supabase.com) - Backend infrastructure
- [PDF.js](https://mozilla.github.io/pdf.js/) - PDF rendering
- [Tesseract.js](https://tesseract.projectnaptha.com/) - OCR engine

---

## 🎯 Summary

ComplianceReader turns "I think they read it" into **"I can prove they read it."**

**Features:**
- PDF upload with automatic OCR
- Page-by-page analytics tracking
- Real-time compliance dashboards
- Exportable audit reports

**Perfect for:**
- HR departments
- Safety teams
- Legal compliance
- Training programs

**Pricing:**
- $15-25/user/month
- 100-person company = $1,500-2,500/month

**Get Started:**
1. Run database-schema.sql in Supabase
2. Update credentials in HTML files
3. Deploy to Vercel/Netlify
4. Start tracking compliance!

---

**Ready to launch? Let's go! 🚀**
