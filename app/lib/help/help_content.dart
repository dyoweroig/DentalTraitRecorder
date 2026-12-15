import '../platform.dart';

/// Help for each screen: the ? button shows the points, the first visit shows the tip.
enum HelpTopic { home, newProject, connect, signIn, units, summary, settings, entry, unit, members }

typedef HelpPoint = ({String heading, String body});

class HelpText {
  const HelpText({required this.title, required this.tip, required this.points});

  final String title;

  /// One sentence, at most 140 characters.
  final String tip;
  final List<HelpPoint> points;
}

/// The help of a screen on this device: a phone does less than a computer.
HelpText helpFor(HelpTopic topic) => (isMobile ? _phoneTexts[topic] : null) ?? helpTexts[topic]!;

const helpTexts = <HelpTopic, HelpText>{
  HelpTopic.home: HelpText(
    title: 'Projects',
    tip: 'A project holds the teeth of one study. Create one to start; you do not need an account.',
    points: [
      (
        heading: 'Projects on this computer',
        body: 'New project creates a single file in Documents, inside the Dental Trait Recorder folder. It works '
            'without internet and nobody else sees it.'
      ),
      (
        heading: 'Team projects',
        body: "These live on your team's own server, so several people can record in the same project. Press "
            'Connect to a team to add the server to this device.'
      ),
      (
        heading: 'Opening a project from elsewhere',
        body: 'Open project… opens a project file copied from another computer. A backup is better opened with '
            'Restore, in Settings, because that keeps the original apart.'
      ),
      (
        heading: 'Your observer ID',
        body: 'The initials at the top are saved with every tooth you record. Press them to change them.'
      ),
    ],
  ),
  HelpTopic.newProject: HelpText(
    title: 'New project',
    tip: 'Keep the labels you need and untick the rest. You can change them later.',
    points: [
      (
        heading: 'What labels are for',
        body: 'Labels describe an individual (site, period, sex) or a single tooth (wear, preservation). They '
            'become columns in the Excel file, and you can split the summary by them.'
      ),
      (
        heading: 'Individual or tooth',
        body: 'Choose the level with care when you add a label. It cannot be changed once the label exists.'
      ),
      (
        heading: 'Where the project is kept',
        body: 'If you are signed in to a team server, you can create the project there. A project on this computer '
            'can be moved to the team later with Share with a team, in Settings.'
      ),
    ],
  ),
  HelpTopic.connect: HelpText(
    title: 'Team server',
    tip: 'If someone on your team already set up the server, all you need is their connection code.',
    points: [
      (
        heading: 'Joining a team',
        body: 'Paste the connection code under Join a team and press Connect. It starts with DTR1. and you only do '
            'this once on each device. Then sign in.'
      ),
      (
        heading: 'Setting up the server',
        body: 'One person does this, once for the whole team. It takes about fifteen minutes and the full guide '
            'shows every page.'
      ),
      (
        heading: 'What the code contains',
        body: 'The address of the server and its public key. It holds no password, so you can send it by email. '
            'Only people added as members can open a project.'
      ),
      (
        heading: 'If it cannot reach the server',
        body: 'Check the internet connection and, if you use one, your VPN. A free server that nobody has used for '
            'some days may be paused; whoever runs it can wake it at supabase.com.'
      ),
    ],
  ),
  HelpTopic.signIn: HelpText(
    title: 'Signing in',
    tip: "Use the account of your team's server. It is not your supabase.com account.",
    points: [
      (
        heading: 'Which account is this?',
        body: "It belongs to your team's server and only works in this app. Its password is the one chosen when the "
            'account was made, not the password of your email.'
      ),
      (
        heading: 'You have no account yet',
        body: "Ask whoever runs your team's server to create it and give you the password. Create account works only "
            'on servers set up to send email, which the free ones are not.'
      ),
      (
        heading: 'Wrong email or password',
        body: "Ask whoever runs the server to delete your account and add it again with the same email and a new "
            'password. Your projects and your role stay.'
      ),
    ],
  ),
  HelpTopic.units: HelpText(
    title: 'Units',
    tip: 'Each row is an individual or an isolated tooth. Press New entry to record a tooth.',
    points: [
      (
        heading: 'Individuals and isolated teeth',
        body: 'An individual groups all its teeth under one ID. An isolated tooth is kept alone under its inventory '
            'number, and you can move it into an individual later.'
      ),
      (
        heading: 'Finding a unit',
        body: 'Search by ID, or press the label buttons to show only some units. Press a button again to remove that '
            'filter.'
      ),
      (
        heading: 'Excel',
        body: 'The table icon at the top makes the Excel file, with everything recorded so far.'
      ),
      (
        heading: 'What the box at the top says (team projects)',
        body: 'Synced: all your work is on the server. Pending: some changes are still going up. Offline: they stay '
            'on this computer and go up later. Conflict: someone else changed the same thing; press it to choose. '
            'Sync problem: the server refused something; rest the mouse on it to read why.'
      ),
    ],
  ),
  HelpTopic.summary: HelpText(
    title: 'Summary',
    tip: 'A quick count of what you have recorded, grade by grade.',
    points: [
      (
        heading: 'By teeth or by individuals',
        body: 'Teeth counts every tooth. Individuals counts each person once per trait, with the highest grade of '
            'the two sides; isolated teeth are left out.'
      ),
      (
        heading: 'Why there are no percentages of presence',
        body: 'Presence depends on a breakpoint, and you choose it in the Excel file. There you can switch between '
            'Irish et al. 2020 and your own, and the frequencies change at once.'
      ),
      (
        heading: 'Scores that are not counted',
        body: 'The table leaves out teeth marked Not observable, milk teeth, and scores that cannot be placed because '
            'the jaw is unknown. The number of teeth at the top counts them all.'
      ),
    ],
  ),
  HelpTopic.settings: HelpText(
    title: 'Settings',
    tip: 'Labels, traits and backups of this project are set here.',
    points: [
      (
        heading: 'Labels',
        body: 'Deleting a label also deletes what was written in it, in every unit and tooth. The app tells you how '
            'many before it does so.'
      ),
      (
        heading: 'Active traits',
        body: 'Switch off the traits you do not score and they leave the entry form. Scores you already recorded '
            'are kept and still go to Excel.'
      ),
      (
        heading: 'Roles in a team project',
        body: 'Owners change labels, traits and members. Editors record and correct teeth. Viewers look and export.'
      ),
      (
        heading: 'Backups',
        body: 'The app saves a copy every day and when you close the project, and keeps the last twenty. Restore '
            'makes a separate copy, which you open from the projects list. The current project is not touched.'
      ),
    ],
  ),
  HelpTopic.entry: HelpText(
    title: 'Recording a tooth',
    tip: 'Choose the tooth and its traits appear. Tap the drawing that looks like yours.',
    points: [
      (
        heading: 'Choosing a grade',
        body: 'Tap a drawing to choose it and tap it again to clear it. The ⓘ button shows the drawings larger, with '
            'a description of every grade.'
      ),
      (
        heading: 'Not observable is not grade 0',
        body: 'Grade 0 means you looked and the trait is absent. Use Not observable when wear, breakage or calculus '
            'hides it. If you leave a trait blank, it counts as not scored.'
      ),
      (
        heading: 'Unknown jaw or side',
        body: 'You can save a tooth without knowing them. If a trait is scored in both jaws and the jaw is unknown, '
            'that score stays out of the totals by individual. The form tells you when this happens.'
      ),
      (
        heading: 'Several teeth of one individual',
        body: 'Save & next tooth saves and keeps the same individual, ready for the next one.'
      ),
      (
        heading: 'Milk teeth',
        body: 'You can record them with their labels. Traits are scored only on permanent teeth.'
      ),
    ],
  ),
  HelpTopic.unit: HelpText(
    title: 'An individual or isolated tooth',
    tip: 'Everything about this unit: its labels, its teeth, and any teeth that never formed.',
    points: [
      (
        heading: 'Congenitally absent teeth',
        body: 'Add a tooth here only if it never formed. A tooth lost in life or after death is not congenitally '
            'absent.'
      ),
      (
        heading: 'Moving an isolated tooth',
        body: 'Move into an individual… puts the tooth with the rest and keeps its inventory number. You can undo it '
            'from the menu beside the tooth, with Split out as isolated tooth.'
      ),
      (
        heading: 'Traits of the jaws',
        body: 'Palatine torus, mandibular torus and rocker jaw are scored here, because they belong to the jaw and '
            'not to a tooth.'
      ),
    ],
  ),
  HelpTopic.members: HelpText(
    title: 'Members',
    tip: 'Add each person by email and choose what they may do.',
    points: [
      (
        heading: 'Roles',
        body: 'Owners can change everything, members included. Editors record teeth and export. Viewers only look '
            'and export.'
      ),
      (
        heading: 'Adding someone',
        body: 'Type the email of their account on the server. The app sends no message, so tell them yourself and '
            'send them the connection code.'
      ),
      (
        heading: 'Removing someone',
        body: 'They can no longer open the project on the server. A copy they already had on their computer stays '
            'there to read. Nothing they change in it reaches the team.'
      ),
    ],
  ),
};

const _phoneTexts = <HelpTopic, HelpText>{
  HelpTopic.home: HelpText(
    title: 'Projects',
    tip: "The phone works with your team's projects. Connect with the code you were given, then sign in.",
    points: [
      (
        heading: 'What you need',
        body: "The connection code of your team's server, and an account on it. Whoever runs the server gives you "
            'both.'
      ),
      (
        heading: 'Team projects',
        body: 'After signing in you see the projects you were added to. Press one to open it. The first time needs '
            'the internet.'
      ),
      (
        heading: 'What needs a computer',
        body: 'New projects, labels, active traits, members and backups. The Windows version of the app does all of '
            'that, also for team projects.'
      ),
      (
        heading: 'Your observer ID',
        body: 'The initials at the top are saved with every tooth you record. Press them to change them.'
      ),
    ],
  ),
  HelpTopic.units: HelpText(
    title: 'Units',
    tip: 'Each row is an individual or an isolated tooth. Press New entry to record a tooth.',
    points: [
      (
        heading: 'Individuals and isolated teeth',
        body: 'An individual groups all its teeth under one ID. An isolated tooth is kept alone under its inventory '
            'number, and you can move it into an individual later.'
      ),
      (
        heading: 'Finding a unit',
        body: 'Search by ID, or press Filters to show only some units. Press a button again to remove that filter.'
      ),
      (
        heading: 'Excel',
        body: 'The table icon at the top makes the Excel file, and you choose where to send it.'
      ),
      (
        heading: 'What the box at the top says',
        body: 'Synced: all your work is on the server. Pending: some changes are still going up. Offline: you can '
            'look, but saving needs a connection. Conflict: someone else changed the same thing; press it to choose. '
            'Sync problem: the server refused something; hold your finger on it to read why.'
      ),
    ],
  ),
  HelpTopic.settings: HelpText(
    title: 'Settings',
    tip: 'Your observer ID and the labels of this project. Labels and traits are changed on a computer.',
    points: [
      (
        heading: 'Labels, traits and members',
        body: 'The owner of the project changes them on a computer, and the change reaches this phone by itself.'
      ),
      (
        heading: 'Roles',
        body: 'Owners change labels, traits and members. Editors record and correct teeth. Viewers look and export.'
      ),
      (
        heading: 'Backups',
        body: 'Phones make none. Open the project on a computer now and then, and it will keep copies there.'
      ),
    ],
  ),
};
