# Redmine Weight Scoring - Quick Start Guide

## 🎯 What This Plugin Does

1. **Enforces weight assignment** before work starts
2. **Locks weight** after work begins (prevents gaming)
3. **Calculates performance scores** based on:
   - Ticket weight (complexity)
   - Delivery timeliness
   - Quality of work
4. **Generates reports** showing employee rankings and detailed breakdowns

## 📦 What You Get

### Files Provided:
- `redmine_weight_scoring/` - Complete plugin folder
- `redmine_weight_scoring.tar.gz` - Compressed archive for easy upload
- `README.md` - Full documentation
- `INSTALLATION.md` - Step-by-step setup guide

### Plugin Features:
✅ Weight validation (1, 3, 5, 8, 13)
✅ Guardrails (can't change weight after In Progress)
✅ Automatic score calculation
✅ Monthly performance reports
✅ Employee ranking system
✅ Detailed issue breakdowns
✅ Configurable scoring factors

## 🚀 Installation (30 minutes)

### Quick Steps:

1. **Upload plugin to server:**
   ```bash
   scp -i redmine.pem -r redmine_weight_scoring ubuntu@34.212.4.24:/opt/redmine/plugins/
   ```

2. **Set permissions:**
   ```bash
   ssh ubuntu@34.212.4.24 -i redmine.pem
   sudo chown -R redmine:redmine /opt/redmine/plugins/redmine_weight_scoring
   sudo systemctl restart redmine
   ```

3. **Create 3 custom fields in Redmine Admin:**
   - Ticket Weight (List: 1,3,5,8,13) - Required
   - Quality Outcome (List: No rework, Minor rework, Major rework)
   - Delivery Status (List: On time, Late, Reopened)

4. **Configure plugin:**
   - Administration → Plugins → Redmine Weight Scoring → Configure

5. **Set permissions:**
   - Administration → Roles → Enable "View performance reports"

**Full details in INSTALLATION.md**

## 📊 How Scoring Works

### Formula:
```
Ticket Score = Weight × Completion Factor × Quality Factor
Employee Monthly Score = Sum of all Ticket Scores
```

### Example Scores:

**Perfect Ticket (Weight 5):**
- Delivery: On time (1.0)
- Quality: No rework (1.0)
- **Score: 5.0**

**Late with Rework (Weight 8):**
- Delivery: Late (0.8)
- Quality: Minor rework (0.9)
- **Score: 5.76**

**Reopened Issue (Weight 3):**
- Delivery: Reopened (0.6)
- Quality: Major rework (0.7)
- **Score: 1.26**

## 🎓 Weight Guide (For Your Team)

| Weight | Complexity | Examples |
|--------|------------|----------|
| **1** | Trivial | Config change, typo fix, small data update |
| **3** | Small | Simple bug fix, minor UI tweak |
| **5** | Medium | Feature modification, API integration |
| **8** | Large | Complex logic, significant refactoring |
| **13** | Very Large | High-risk change, cross-system impact |

## 📈 Using the Reports

### View Monthly Rankings:
1. Click **Performance Reports** in top menu
2. Select month/year
3. See employee scores ranked

### View Employee Details:
1. From rankings, click **View Details**
2. See all completed issues
3. Review score breakdown per ticket

### Export for Review:
- Use browser print → Save as PDF
- Or copy table data to spreadsheet

## ⚙️ Workflow Integration

### For Developers:
1. Create ticket
2. Set **Ticket Weight** (get approval from Tech Lead if needed)
3. Start work (status → In Progress)
4. Complete work
5. QA/PM sets **Delivery Status** and **Quality Outcome**

### For Managers:
1. Review weight assignments during sprint planning
2. Monitor progress during sprint
3. Review monthly performance reports
4. Use data for 1-on-1s and performance reviews

### For QA/PM:
1. When closing tickets, set:
   - **Delivery Status:** On time / Late / Reopened
   - **Quality Outcome:** No rework / Minor / Major rework
2. These directly affect developer scores

## 🔒 Guardrails in Action

**Scenario 1: Forgot to set weight**
- Developer tries to move ticket to "In Progress"
- ❌ Error: "Ticket weight must be set before moving to In Progress"
- Developer sets weight first ✅

**Scenario 2: Want to change weight mid-work**
- Developer realizes ticket is actually Weight 8, not 5
- Tries to change weight while In Progress
- ❌ Error: "Weight cannot be changed after In Progress"
- Prevents retroactive adjustments

## 🎯 Success Metrics

After 1 month of use, you should see:
- ✅ 100% of tickets have weights assigned
- ✅ Reduced weight changes after work starts
- ✅ Better work estimation
- ✅ Fair performance comparison
- ✅ Data-driven performance discussions

## 📞 Support

**Installation issues?**
→ See INSTALLATION.md troubleshooting section

**Configuration questions?**
→ See README.md detailed documentation

**Custom modifications needed?**
→ Plugin code is well-commented and modifiable

## 📁 File Structure

```
redmine_weight_scoring/
├── init.rb                          # Plugin registration
├── README.md                        # Full documentation
├── INSTALLATION.md                  # Setup guide
├── lib/
│   └── issue_patch.rb              # Weight validation logic
├── app/
│   ├── controllers/
│   │   └── weight_reports_controller.rb  # Reports logic
│   └── views/
│       ├── weight_reports/
│       │   ├── index.html.erb      # Monthly overview
│       │   └── employee.html.erb   # Employee details
│       └── settings/
│           └── _weight_scoring_settings.html.erb
├── config/
│   ├── routes.rb                   # URL routing
│   └── locales/
│       └── en.yml                  # English translations
```

## 🔄 Next Steps

1. ✅ Install plugin (follow INSTALLATION.md)
2. ✅ Test with sample issues
3. ✅ Train team on weight definitions
4. ✅ Roll out to production
5. ✅ Review first month's reports
6. ✅ Adjust scoring factors if needed
7. ✅ Integrate into performance review process

---

**Ready to install?** Start with INSTALLATION.md

**Questions about scoring?** See README.md examples

**Good luck! 🚀**
