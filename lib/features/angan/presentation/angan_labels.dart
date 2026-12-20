/// Where a shared angan leads.
const anganShareLink = 'https://www.rvastrovastu.com/app/#/angan';

String anganVisitorEmoji(String id) => switch (id) {
  'peacock' => '🦚',
  'parrot' => '🦜',
  'cow' => '🐄',
  'butterfly' => '🦋',
  'squirrel' => '🐿️',
  _ => '🐦',
};

String anganDecorEmoji(String id) => switch (id) {
  'toran' => '🌼',
  'bell' => '🔔',
  'kalash' => '🏺',
  'mango' => '🍃',
  'lotusRangoli' => '🪷',
  _ => '🪔',
};
