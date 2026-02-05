# Installation Guide - Redmine Weight Scoring Plugin

## Prerequisites
- Redmine 6.1 installed
- Administrator access
- SSH access to server

## Step-by-Step Installation

### Part 1: Install the Plugin (5 minutes)

1. **Copy plugin to Redmine**
   ```bash
   # SSH into your server
   ssh ubuntu@34.212.4.24 -i redmine.pem
   
   # Navigate to plugins directory
   cd /opt/redmine/plugins
   
   # Copy the plugin folder
   # (Upload the folder via SCP first, or create it manually)
   ```

2. **Set correct permissions**
   ```bash
   sudo chown -R redmine:redmine /opt/redmine/plugins/redmine_weight_scoring
   sudo chmod -R 755 /opt/redmine/plugins/redmine_weight_scoring
   ```

3. **Restart Redmine**
   ```bash
   sudo systemctl restart redmine
   # or if using Passenger
   sudo touch /opt/redmine/tmp/restart.txt
   ```

### Part 2: Create Custom Fields (10 minutes)

Login to Redmine as Administrator, then:

#### Field 1: Ticket Weight

1. Go to **Administration** → **Custom fields** → **New custom field**
2. Select **Issues** and click **Next**
3. Fill in:
   - **Format:** List
   - **Name:** `Ticket Weight` (⚠️ exact name!)
   - **Multiple values:** ❌ (unchecked)
   - **Possible values:** (add one per line)
     ```
     1
     3
     5
     8
     13
     ```
   - **Default value:** (leave empty)
   - **Required:** ✅ (checked)
   - **For all projects:** ✅ (checked)
   - **Used as a filter:** ✅ (checked)
4. Click **Save**
5. On the next page, check these **Trackers:**
   - ✅ Bug
   - ✅ Feature
   - ✅ Task
6. Click **Save**

#### Field 2: Quality Outcome

1. Click **New custom field** → **Issues** → **Next**
2. Fill in:
   - **Format:** List
   - **Name:** `Quality Outcome` (⚠️ exact name!)
   - **Possible values:** (add one per line)
     ```
     No rework
     Minor rework
     Major rework
     ```
   - **For all projects:** ✅
3. Click **Save**
4. Enable for trackers: Bug, Feature, Task
5. Click **Save**

#### Field 3: Delivery Status

1. Click **New custom field** → **Issues** → **Next**
2. Fill in:
   - **Format:** List
   - **Name:** `Delivery Status` (⚠️ exact name!)
   - **Possible values:** (add one per line)
     ```
     On time
     Late
     Reopened
     ```
   - **For all projects:** ✅
3. Click **Save**
4. Enable for trackers: Bug, Feature, Task
5. Click **Save**

### Part 3: Configure Plugin (5 minutes)

1. Go to **Administration** → **Plugins**
2. Find **Redmine Weight Scoring** in the list
3. Click **Configure**
4. Review the default settings (recommended to keep as-is):
   - ✅ Lock weight after issue is In Progress
   - Completion factors: 1.0 / 0.8 / 0.6
   - Quality factors: 1.0 / 0.9 / 0.7
5. Click **Apply**

### Part 4: Set Permissions (5 minutes)

1. Go to **Administration** → **Roles and permissions**

#### For Managers/Admins:
2. Click on **Manager** role
3. Scroll to **Time tracking** section
4. Check:
   - ✅ Approve ticket weight
   - ✅ View performance reports
5. Click **Save**

#### For Developers:
6. Click on **Developer** role
7. Scroll to **Time tracking** section
8. Check:
   - ✅ View performance reports (optional)
9. Click **Save**

### Part 5: Test the System (10 minutes)

#### Test Weight Guardrail:

1. Create a new issue
2. Try to change status to "In Progress" **without** setting weight
   - ❌ Should show error: "Ticket weight must be set"
3. Set weight to "5"
4. Change status to "In Progress"
   - ✅ Should save successfully
5. Try to change weight to "8"
   - ❌ Should show error: "Weight cannot be changed after In Progress"

#### Test Scoring:

1. Create a test issue with:
   - Weight: 5
   - Status: Resolved
   - Delivery Status: On time
   - Quality Outcome: No rework
2. Click **Performance Reports** in top menu
3. You should see the employee with score = 5.0

## Verification Checklist

- [ ] Plugin appears in Administration → Plugins
- [ ] All three custom fields exist with exact names
- [ ] Custom fields appear on issue forms
- [ ] Weight validation works (can't go In Progress without weight)
- [ ] Weight locking works (can't change after In Progress)
- [ ] "Performance Reports" menu appears in top navigation
- [ ] Reports show test data correctly

## Troubleshooting

### Plugin doesn't appear in Plugins list
```bash
# Check plugin is in correct location
ls -la /opt/redmine/plugins/redmine_weight_scoring/init.rb

# Check for errors in Redmine log
tail -f /opt/redmine/log/production.log

# Restart again
sudo systemctl restart redmine
```

### Custom fields not showing on issues
- Verify field names are **exact:** "Ticket Weight", "Quality Outcome", "Delivery Status"
- Check fields are enabled for Bug/Feature/Task trackers
- Check fields are enabled for your project

### Permission errors
- Make sure you're logged in as admin
- Check role permissions are saved
- Try logging out and back in

### Reports not showing data
- Ensure issues are in "Closed" or "Resolved" status
- Check the date range matches when issues were completed
- Verify custom field values are set

## Next Steps

1. **Communicate to team:**
   - Share the weight definition guide
   - Explain the scoring system
   - Set expectations for weight approval

2. **Create workflow:**
   - Tech Lead approves weights before sprint
   - QA/PM sets Delivery Status and Quality Outcome
   - Monthly reviews using Performance Reports

3. **Customize as needed:**
   - Adjust scoring factors based on team feedback
   - Add additional custom fields if required
   - Create custom queries for specific reporting needs

## Support

If you encounter issues:
1. Check the Redmine logs: `/opt/redmine/log/production.log`
2. Verify file permissions: `ls -la /opt/redmine/plugins/redmine_weight_scoring`
3. Review this installation guide again
4. Contact your system administrator

---

**Installation Time:** ~30-40 minutes
**Difficulty:** Medium
**Requires:** Administrator access + SSH access
