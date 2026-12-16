// Fills a Google Form with the survey's 15 questions. Paste into script.google.com, set FORM_ID, click Run.
// It refuses to run on a form that already has questions. Do not reorder the questions:
// convert_google_form.R reads the columns by position and expects these exact option labels.
var FORM_ID = '1uh36kY-a096DJz-NItBpuDp4E0u0De3L4Ew-W-S6jS8';

function createSurvey() {
  var form = FormApp.openById(FORM_ID);
  form.getItems().forEach(function (i) { if (i.getTitle() === '') form.deleteItem(i); }); // blank placeholder
  if (form.getItems().length > 0) throw new Error('Form already has questions; delete them first.');
  form.setTitle('Student Habits and Stress Survey');
  form.setDescription('Hello! We are a group of students studying how everyday habits like sleep, screen time and ' +
    'exercise are linked to stress in student life.\n\n' +
    'This quick survey takes about 3 minutes. Your answers are completely anonymous: we do not ask for your name, ID, ' +
    'email or phone number, and we only use the results as combined statistics.\n\n' +
    'Taking part is voluntary, and you can leave at any time without answering. There are no right or wrong answers, ' +
    'so please answer honestly about the last 7 days (and the last month for the stress questions).\n\n' +
    'Thank you for your time and help!');

  function choice(title, options) {
    form.addMultipleChoiceItem().setTitle(title).setChoiceValues(options).setRequired(true);
  }

  var SLEEP = ['Under 4', '4 to under 5', '5 to under 6', '6 to under 7', '7 to under 8', '8 to under 9', '9 or more'];
  var SCREEN = ['Under 2', '2 to under 4', '4 to under 6', '6 to under 8', '8 to under 10', '10 to under 12', '12 or more'];
  var EXERCISE = ['0 (none)', 'Under 1', '1 to under 2', '2 to under 3', '3 to under 4', '4 to under 6', '6 to under 8', '8 or more'];

  choice('I am a current undergraduate student and agree to take part.', ['Yes', 'No']);
  choice('Gender', ['Female', 'Male', 'Other', 'Prefer not to say']);
  choice('Over the last 7 days, how many hours did you sleep per night on average?', SLEEP);
  choice('Over the last 7 days, how many hours per day did you use screens (phone, computer, TV) on average?', SCREEN);
  choice('Over the last 7 days, how many hours in total did you do moderate or vigorous exercise?', EXERCISE);

  // Ten original stress items, scored Never = 0 ... Very often = 4. Items 4, 5, 7 and 8 are positively
  // worded: analysis.R reverse-scores exactly those four, so keep their positions.
  var stem = 'In the last month, how often have you ';
  var items = [
    'felt unable to keep up with your coursework?',
    'felt nervous or tense?',
    'felt overwhelmed by the things you had to do?',
    'felt confident that you could handle your problems?',
    'felt that things were going your way?',
    'found it hard to relax?',
    'felt on top of your responsibilities?',
    'felt in control of how you spend your time?',
    'felt irritable or easily annoyed?',
    'felt worried about your future results or plans?'
  ];
  items.forEach(function (text) {
    choice(stem + text, ['Never', 'Almost never', 'Sometimes', 'Fairly often', 'Very often']);
  });
  Logger.log(form.getEditUrl());
}
