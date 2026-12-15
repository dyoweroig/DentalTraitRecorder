# Dental Trait Recorder: user guide

Version 1.0.0

Dental Trait Recorder is for scoring dental morphology with ASUDAS, the Arizona State University Dental Anthropology System. You choose a tooth, the app shows the traits that can be scored on it, and you tap the drawing that looks like the tooth in your hand. When you finish, it writes an Excel file that is ready to analyse.

You can work alone on one computer, with no account and no internet. If several people record the same collection, your team can share projects through its own free server. Chapter 6 explains how.

Every screen has a **?** button with a short explanation. This guide goes into more detail.

## 1. Install

### Windows

1. Download the file ending in `windows.zip` and unzip it. Keep the whole folder together, because the program needs the files around it.
2. Open the folder and double-click `dental_trait_recorder.exe`.
3. Windows may show a blue box saying it protected your PC. It does this with any program that has no paid certificate. Press **More info** and then **Run anyway**.

You need Windows 10 or 11, 64-bit. To remove the app, delete the folder. Your projects are kept somewhere else, in Documents, so they stay.

### Android

1. Download the file ending in `android.apk` on your phone and open it.
2. Android asks whether you trust the app you downloaded it with. Allow it and go back.
3. Press **Install**. If Android warns that it does not know the app, choose to install it anyway. The warning appears because the app does not come from Google Play.

You need Android 7 or later on a 64-bit phone, which covers almost every phone sold in recent years.

If you tried a test version before 1.0.0, uninstall it first. Android will not install one over the other.

The phone works with team projects only, so you need a team server before it is of any use. To work alone, use a computer.

## 2. Your first project

The first time you open the app it asks for an **observer ID**. Your initials are enough. They are saved with every tooth you record, so that you can tell later who scored what.

![The home screen](images/home.png)

1. Press **New project** and give it a name.
2. Look at the list of labels. Labels are the things you want to note besides the traits, such as site, period or tooth wear. Untick the ones you will not use, or press **Add label** to make your own.
3. Press **Create**.

![Creating a project](images/new-project.png)

The project is saved as one file in `Documents/Dental Trait Recorder`. You do not have to save as you work.

## 3. Recording teeth

An open project has three tabs. **Units** lists the individuals and isolated teeth you have recorded.

![The list of units](images/units.png)

Press **New entry**. The form has three parts: who the tooth belongs to, which tooth it is, and its traits.

![Recording an upper right first molar](images/entry.png)

### Who it belongs to

- **New individual**: write its ID, for example `T1-09`. An ID can be used only once in a project.
- **Existing individual**: search for it in the list.
- **Isolated tooth**: for a tooth found alone. Write its inventory number.

### Which tooth

Choose dentition, jaw, side and tooth type. Premolars are called P3 and P4, as is usual in dental anthropology: P3 is the one next to the canine.

You can choose **Unknown** for the jaw or the side. A trait that exists in only one jaw is still counted. If a trait is scored in both jaws, the app cannot tell which one your tooth belongs to, so that score is kept in the Teeth sheet but left out of the totals by individual. The form warns you when this happens.

### The traits

Only the traits scored on that tooth appear. Tap a drawing to choose the grade, and tap it again to clear it.

Some grades show two numbers, such as `5 = 4`. The first is the code the app saves and the second is the published grade. A few ASUDAS scales have grades like 3.5 or 1A, which are awkward in statistics, so the app gives whole numbers to the entire scale. The Coding sheet of the Excel file lists every change.

The **ⓘ** button opens the drawings at a larger size, with a description of each grade and the published breakpoints. You can also choose the grade there.

![Larger drawings of the hypocone](images/trait-info.png)

The drawings are schematic. They help you recognise a grade, but they do not replace the ASUDAS plaques or the published descriptions.

### Absent, not observable or blank

These three mean different things, and mixing them up changes your frequencies.

| What you do | What it means | In Excel |
|---|---|---|
| Grade 0 | You could see the area and the trait is not there | `0` |
| **Not observable** | Wear, breakage, calculus or a filling hides it | `NA` |
| Leave it blank | You did not score it | empty cell |

If the crown is too worn to score anything, press **No trait observable** at the top. It marks every trait you have not scored yet.

### Saving

**Save** goes back to the list. **Save & next tooth** keeps the same individual and clears the rest, which is quicker when you have a whole dentition in front of you.

If the individual already has that tooth, the app asks before saving a second one. Sometimes that is right, for instance with two fragments.

### Milk teeth

You can record deciduous teeth with their labels. They have no traits in this version.

### The page of an individual

Press an individual in the list to see its page.

![The page of an individual](images/unit.png)

Here you can correct labels, open a tooth to change it, and score the three traits that belong to the jaws: palatine torus, mandibular torus and rocker jaw.

Under **Congenitally absent**, add only teeth that never formed. A tooth lost during life or after death does not belong there.

If you find out who an isolated tooth belongs to, open it and press **Move into an individual…**. It keeps its inventory number. To undo it, open the menu beside the tooth and choose **Split out as isolated tooth**.

## 4. Labels and traits

Open **Settings** inside the project.

![Labels in Settings](images/settings-labels.png)

- **Labels** can be added, renamed, reordered or deleted at any time. When you delete one, everything written in it disappears from every tooth and individual. The app tells you how many are affected and asks first.
- A label belongs either to the individual or to the tooth. Choose with care, because you cannot change it afterwards.
- **Active traits** lets you hide the traits you do not score. The form gets shorter, and scores you already recorded are kept.

The **Summary** tab counts what you have so far, grade by grade.

![The summary](images/summary.png)

It does not say how many individuals have a trait, because that depends on where you put the breakpoint. You decide that in Excel.

## 5. The Excel file

Press the table icon at the top right of the project. You can split the summary by a label, for example by site or by sex. The file is saved in `Documents/Dental Trait Recorder/Exports`. On a phone, you choose where to send it.

### The seven sheets

| Sheet | What it holds |
|---|---|
| Teeth | One row per tooth, with its labels and the codes as you recorded them |
| Individuals | One row per individual, with one code per trait and tooth |
| Breakpoints | Which codes count as present for each trait |
| Presence | The Individuals sheet turned into 1 (present), 0 (absent) and `NA` |
| Summary | Frequencies and sample sizes |
| Coding | The codes that differ from the published grades |
| Info | The rules, how to cite the app, and the definition of every code |

### Choosing the breakpoint

A breakpoint is the grade from which you call a trait present. Open the **Breakpoints** sheet and press cell **B1**.

![The Breakpoints sheet](images/excel-breakpoints.png)

- **Irish et al. 2020** uses the breakpoints in Table 3 of that article, converted to the codes of this file. This is what you get if you change nothing.
- **Custom** uses column D. It starts as a copy of the other one, and you can write your own. List the codes that count as present, separated by commas: `2,3,4,5,6`.

Presence and Summary change at once. Your original grades do not.

A few traits have no codes because that article gives no breakpoint for them. Choose Custom and write yours if you need them.

### One score per individual

In the Individuals sheet, when both sides are scored, the higher grade is used. This is the individual count method. Interruption groove, groove pattern and upper lateral incisor variants are categories and not steps of a scale, so for them the app uses the right side, then the left if the right is missing.

Isolated teeth are in the Teeth sheet but not in Individuals, because we do not know whose they are.

## 6. Working as a team

A team shares projects through its own server. Dental Trait Recorder uses Supabase for this, a service whose free plan is enough for a normal project. The data stays in your team's Supabase account. The author of the app cannot see it.

One person sets up the server, once. Everyone else only has to paste a code.

### Two different accounts

This confuses almost everybody, so it is worth reading.

| Account | Who has it | What it is for |
|---|---|---|
| **supabase.com** | Only the person who runs the server | Managing the server, in a web browser |
| **Team account** | Everyone on the team, that person included | Signing in inside Dental Trait Recorder |

Even with the same email, they are separate accounts with separate passwords.

### Part A. Setting up the server (one person, about 15 minutes)

**1. Create the Supabase project.** Go to `supabase.com`, sign up, and create an organisation on the Free plan. Then press **New project**.

- Name: anything you like, such as `dental-traits`.
- Database password: press the button that generates one and keep it somewhere safe. The app never asks for it.
- Region: the one nearest to you. Teams in the European Union may want a European region.
- Leave everything else as it is.

Wait a couple of minutes while it starts. The Free plan allows two active projects per person. If you already have two, you will have to pause one.

Use a new project. Do not install this in a project that already serves another program.

**2. Install the tables.** In Dental Trait Recorder press **Connect to a team** and then **Copy setup SQL**. Back in Supabase, open **SQL Editor** from the bar on the left, paste, and press **Run**.

![The SQL Editor](images/supabase-sql.png)

It should say `Success. No rows returned`. Do this only once.

**3. Check that Confirm email is on.** It is under **Authentication**, **Sign In / Providers**.

![Confirm email is on](images/supabase-confirm-email.png)

People are added to a project by their email. With this setting on, nobody can take a place by signing up with an address that is not theirs.

**4. Create the team accounts.** Under **Authentication**, **Users**, press **Add user** and **Create new user**. Make one for each person, starting with yourself. Leave **Auto Confirm User** ticked and give each person their password.

![Adding a user](images/supabase-add-user.png)

Write each password in a note first and paste it from there. The form does not show what you type, and a slip here will look like a wrong password later.

When everyone has an account, you can switch off **Allow new users to sign up**, on the page of the previous step. After that, only you can add people.

**5. Copy the address and the key.** Go to the project's home page and press **Copy**, beside the address. You need the **Project URL** and the **Publishable key**.

![The Copy menu](images/supabase-api-key.png)

Supabase also has secret keys. Never share those or paste them anywhere. If you paste one into the app by mistake, it refuses it.

**6. Connect the app.** Paste both into **Connect to a team**, under **Set up your team's server**. Press **Test connection**. If it says the server is ready, press **Connect**.

![Connecting to the server](images/connect.png)

**7. Send the code.** The app now shows a connection code that starts with `DTR1.`. Press **Copy connection code** and send it to your team by email. It holds the address and the public key, and no password.

### Part B. Joining (everyone)

1. Press **Connect to a team**, paste the connection code in the first box and press **Connect**. You only do this once on each device.
2. Go back and press **Sign in**. Use your team account: the email and password you were given, not those of supabase.com or of your mailbox.

![Signing in](images/sign-in.png)

If you have no account, ask whoever runs the server to create it. The **Create account** button works only on servers that have been set up to send email, and a free Supabase project sends none to people outside its organisation.

### Sharing a project

To start a new one, press **New project** and choose **Team server** under Where. To share one you already have, open it and press **Share with a team** in Settings.

Then open **Settings** and **Members**, and add each person by the email of their team account.

![Members of a project](images/members.png)

| Role | Can do |
|---|---|
| Owner | Everything, including labels, active traits and members |
| Editor | Record and correct teeth, export |
| Viewer | Look and export |

The app does not write to them. Let them know yourself.

### While you work

On a computer you can carry on without internet. Your work is saved there first and sent when the connection returns. A phone needs a connection to save.

Phones are for recording and looking. New projects, labels, active traits, members and backups need a computer, so every team needs at least one.

![A team project on a phone](images/phone-units.png)

The form on the phone is the same one, in a single column. To filter the list, press **Filters**.

![Recording on a phone](images/phone-entry.png)

A small box at the top tells you how things are:

- **Synced**: everything is on the server.
- **Pending**: some changes are on their way. This can take half a minute on a slow connection, and you can go on working.
- **Offline**: there is no connection. On a computer your changes wait and go up later.
- **Conflict**: someone else changed the same thing. Press it to decide.
- **Sync problem**: the server refused something, for example because your role changed. Rest the mouse on it to read why, or hold your finger on it on a phone.

### Conflicts

The app never overwrites somebody's work without asking. When two versions do not match, it shows both.

![Two people used the same ID](images/conflict.png)

- **The same tooth was changed twice.** Keep yours or keep theirs.
- **Two people used the same ID.** If it is the same individual, press **Merge into it** and the teeth are put together. If they are different individuals, write another ID and press **Rename mine**.
- **Someone deleted an individual while you were adding teeth to it.** Keep it or delete it. The app tells you how many teeth would be lost.

## 7. Backups

On a computer, the app makes a copy of the open project every day and when you close it, each with its Excel file. It keeps the last twenty. They are in `Documents/Dental Trait Recorder/Backups`, and you can choose another folder in Settings. A folder that is copied to the cloud or to another disk is a good idea: a backup on the same computer is lost with the computer.

To make one now, press **Back up now** in Settings. To recover one, press **Restore** beside it. This makes a separate copy, which you open from the projects list. The current project is not touched. If it was a team project, the copy is yours alone, on this computer.

If the project is lost or does not open, you cannot reach that button. Go to the `Backups` folder, find the newest `.sqlite` file of the project and copy it into `Documents/Dental Trait Recorder`. Then open that copy with **Open project…**. Do not work on the file inside `Backups`, because the app deletes old ones.

**To move a project to another computer**, close it, copy its `.sqlite` file, and open it there with **Open project…**.

Make a copy of team projects too. A server is not a backup: if someone deletes teeth, they are deleted for everyone.

## 8. When something goes wrong

**Wrong email or password.** Check that you are using your team account and not the one of supabase.com. If you have lost the password, ask whoever runs the server. In Supabase, under Authentication and Users, they can delete your account and add it again with the same email and a new password. You lose nothing: your projects and your role go with the email.

**It cannot reach the server.** Check the internet connection and try again. If you use a VPN, switch it on or off. The app follows the proxy set in Windows, which many universities use, but it does not understand automatic configuration scripts. If yours uses one, ask your IT service for the address and port of the proxy.

**It worked last week and now it does not.** Supabase pauses free projects that nobody has used for about a week. Whoever runs the server can open supabase.com and start it again, and the data will be there. Do not leave it paused for months, though: Supabase has limited how long a paused project can be recovered to about 90 days. When a season of work ends, keep a backup on your own disk.

**The app says a file is not a project.** Either it is something else or it was damaged while being copied. Copy it again, or bring back a backup as chapter 7 explains. If it was a team project, move the damaged file somewhere else and open the project from the team list: the app makes a new copy from the server.

**Android refuses to install a new version.** Uninstall the old one and try again. Team projects are on the server. Before you do it, check that the project says Synced.

**Windows does not open the app.** Make sure you unzipped the whole folder and did not open the program from inside the zip.

**Something else.** Write to the project page on GitHub, under Issues. Say what you were doing and copy the message you saw. Do not include real data, passwords or your connection code.

## 9. How to cite, licence and contact

If you use the app in a publication, please cite it:

> Dyowe Roig, A. E. (2026). Dental Trait Recorder (version 1.0.0).

Say also which breakpoints you used. If you kept the ones that come with the file, cite Irish et al. (2020), and cite ASUDAS itself (Turner et al. 1991; Scott and Irish 2017).

Dental Trait Recorder is free software under the MIT licence, made by Albert Epitíe Dyowe Roig, Jilin University. Questions and problems: `github.com/dyoweroig/DentalTraitRecorder`, under Issues.

### References

Irish, J. D., Morez, A., Girdland Flink, L., Phillips, E. L. W., & Scott, G. R. (2020). Do dental nonmetric traits actually work as proxies for neutral genomic data? Some answers from continental- and global-level analyses. *American Journal of Physical Anthropology*, 172(3), 347–375.

Scott, G. R., & Irish, J. D. (2017). *Human Tooth Crown and Root Morphology: The Arizona State University Dental Anthropology System*. Cambridge University Press.

Turner, C. G., II, Nichol, C. R., & Scott, G. R. (1991). Scoring procedures for key morphological traits of the permanent dentition: The Arizona State University dental anthropology system. In M. A. Kelley & C. S. Larsen (Eds.), *Advances in Dental Anthropology* (pp. 13–31). Wiley-Liss.
