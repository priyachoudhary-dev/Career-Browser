// Seed list of professions — same set as the original Flutter app, served via
// the backend's `/api/professions` endpoint. Inserted into the DB on first
// boot; afterwards the admin UI is the source of truth.

export const SEED_PROFESSIONS = [
  // Healthcare
  { slug: 'doctor', name: 'Doctor (MBBS)', category: 'Healthcare', emoji: '🩺', short_hint: 'Diagnose, treat, and care for patients.' },
  { slug: 'dentist', name: 'Dentist', category: 'Healthcare', emoji: '🦷', short_hint: 'Specialist in teeth, gums, and oral health.' },
  { slug: 'physiotherapist', name: 'Physiotherapist', category: 'Healthcare', emoji: '🤸', short_hint: 'Help people recover movement after injury.' },
  { slug: 'clinical-psychologist', name: 'Clinical Psychologist', category: 'Healthcare', emoji: '🧠', short_hint: 'Treat mental health through talk therapy.' },
  { slug: 'nutritionist', name: 'Nutritionist & Dietitian', category: 'Healthcare', emoji: '🥗', short_hint: 'Design food plans that heal and improve life.' },
  { slug: 'veterinarian', name: 'Veterinarian', category: 'Healthcare', emoji: '🐾', short_hint: 'Doctor for animals — pets, farms, wildlife.' },
  { slug: 'paramedic', name: 'Paramedic', category: 'Healthcare', emoji: '🚑', short_hint: 'First responder when minutes save lives.' },

  // Engineering & Tech
  { slug: 'software-engineer', name: 'Software Engineer', category: 'Engineering & Tech', emoji: '💻', short_hint: 'Build apps, websites, and digital products.' },
  { slug: 'data-scientist', name: 'Data Scientist', category: 'Engineering & Tech', emoji: '📊', short_hint: 'Find patterns and stories hidden inside data.' },
  { slug: 'ai-engineer', name: 'AI / ML Engineer', category: 'Engineering & Tech', emoji: '🤖', short_hint: 'Train and ship machine learning systems.' },
  { slug: 'cybersecurity-analyst', name: 'Cybersecurity Analyst', category: 'Engineering & Tech', emoji: '🛡️', short_hint: 'Defend systems against hackers and attacks.' },
  { slug: 'civil-engineer', name: 'Civil Engineer', category: 'Engineering & Tech', emoji: '🏗️', short_hint: 'Design roads, bridges, dams, and buildings.' },
  { slug: 'mechanical-engineer', name: 'Mechanical Engineer', category: 'Engineering & Tech', emoji: '⚙️', short_hint: 'Design machines from cars to factories.' },
  { slug: 'aerospace-engineer', name: 'Aerospace Engineer', category: 'Engineering & Tech', emoji: '🚀', short_hint: 'Build aircraft, satellites, and space systems.' },
  { slug: 'robotics-engineer', name: 'Robotics Engineer', category: 'Engineering & Tech', emoji: '🦾', short_hint: 'Make machines that sense, think, and move.' },
  { slug: 'ux-designer', name: 'UX / Product Designer', category: 'Engineering & Tech', emoji: '🎨', short_hint: 'Design how digital products feel to use.' },
  { slug: 'devops-engineer', name: 'DevOps / Cloud Engineer', category: 'Engineering & Tech', emoji: '☁️', short_hint: 'Run the invisible plumbing of modern apps.' },

  // Sciences
  { slug: 'marine-biologist', name: 'Marine Biologist', category: 'Sciences', emoji: '🐠', short_hint: 'Study life in the oceans — from coral to whales.' },
  { slug: 'wildlife-biologist', name: 'Wildlife Biologist', category: 'Sciences', emoji: '🐅', short_hint: 'Work with tigers, elephants, and ecosystems.' },
  { slug: 'astrophysicist', name: 'Astrophysicist', category: 'Sciences', emoji: '🌌', short_hint: 'Decode the universe — stars, galaxies, black holes.' },
  { slug: 'meteorologist', name: 'Meteorologist', category: 'Sciences', emoji: '🌦️', short_hint: 'Forecast weather and study climate.' },
  { slug: 'geologist', name: 'Geologist', category: 'Sciences', emoji: '🪨', short_hint: 'Read the Earth — rocks, oil, minerals, quakes.' },
  { slug: 'forensic-scientist', name: 'Forensic Scientist', category: 'Sciences', emoji: '🔬', short_hint: 'Use science to solve crimes.' },
  { slug: 'microbiologist', name: 'Microbiologist', category: 'Sciences', emoji: '🧫', short_hint: 'Study the invisible world of microbes.' },
  { slug: 'environmental-scientist', name: 'Environmental Scientist', category: 'Sciences', emoji: '🌿', short_hint: 'Protect ecosystems and tackle pollution.' },

  // Creative & Media
  { slug: 'filmmaker', name: 'Filmmaker / Director', category: 'Creative & Media', emoji: '🎬', short_hint: 'Tell stories through moving images.' },
  { slug: 'animator', name: 'Animator', category: 'Creative & Media', emoji: '✏️', short_hint: 'Bring characters to life frame by frame.' },
  { slug: 'sound-engineer', name: 'Sound Engineer', category: 'Creative & Media', emoji: '🎧', short_hint: 'Shape how music, films, and games sound.' },
  { slug: 'photographer', name: 'Photographer', category: 'Creative & Media', emoji: '📷', short_hint: 'Freeze moments — weddings, wildlife, news.' },
  { slug: 'game-designer', name: 'Game Designer', category: 'Creative & Media', emoji: '🎮', short_hint: 'Design the worlds and rules of video games.' },
  { slug: 'journalist', name: 'Journalist', category: 'Creative & Media', emoji: '📰', short_hint: 'Investigate, report, and inform the public.' },
  { slug: 'author', name: 'Author / Novelist', category: 'Creative & Media', emoji: '📚', short_hint: 'Write fiction or non-fiction for a living.' },
  { slug: 'graphic-designer', name: 'Graphic Designer', category: 'Creative & Media', emoji: '🖌️', short_hint: 'Design logos, posters, packaging, and apps.' },
  { slug: 'music-producer', name: 'Music Producer', category: 'Creative & Media', emoji: '🎹', short_hint: 'Compose, record, and shape recorded music.' },

  // Business & Finance
  { slug: 'chartered-accountant', name: 'Chartered Accountant (CA)', category: 'Business & Finance', emoji: '🧾', short_hint: 'Audit, tax, and financial guardian of businesses.' },
  { slug: 'investment-banker', name: 'Investment Banker', category: 'Business & Finance', emoji: '💼', short_hint: 'Help companies raise money and do mergers.' },
  { slug: 'actuary', name: 'Actuary', category: 'Business & Finance', emoji: '📈', short_hint: 'Calculate the price of risk — insurance, pensions.' },
  { slug: 'management-consultant', name: 'Management Consultant', category: 'Business & Finance', emoji: '🧩', short_hint: 'Solve business problems for top companies.' },
  { slug: 'entrepreneur', name: 'Entrepreneur / Founder', category: 'Business & Finance', emoji: '🚀', short_hint: 'Build a company from an idea.' },
  { slug: 'product-manager', name: 'Product Manager', category: 'Business & Finance', emoji: '🗺️', short_hint: 'Decide what tech products should become.' },
  { slug: 'marketing-manager', name: 'Marketing Manager', category: 'Business & Finance', emoji: '📣', short_hint: 'Get the right product to the right people.' },

  // Public Service & Law
  { slug: 'lawyer', name: 'Lawyer / Advocate', category: 'Public Service & Law', emoji: '⚖️', short_hint: 'Represent clients and argue cases in court.' },
  { slug: 'ias-officer', name: 'IAS Officer', category: 'Public Service & Law', emoji: '🏛️', short_hint: 'Run districts and ministries of India.' },
  { slug: 'ips-officer', name: 'IPS Officer', category: 'Public Service & Law', emoji: '👮', short_hint: "Lead India's police force." },
  { slug: 'judge', name: 'Judge', category: 'Public Service & Law', emoji: '🧑‍⚖️', short_hint: 'Decide cases and uphold the constitution.' },
  { slug: 'diplomat', name: 'Diplomat (IFS)', category: 'Public Service & Law', emoji: '🌐', short_hint: 'Represent India in foreign countries.' },
  { slug: 'urban-planner', name: 'Urban Planner', category: 'Public Service & Law', emoji: '🏙️', short_hint: 'Design the cities of tomorrow.' },
  { slug: 'social-worker', name: 'Social Worker', category: 'Public Service & Law', emoji: '🤝', short_hint: 'Help vulnerable communities build better lives.' },

  // Hospitality & Trades
  { slug: 'chef', name: 'Chef', category: 'Hospitality & Trades', emoji: '👨‍🍳', short_hint: 'Run a kitchen — restaurants, hotels, your own café.' },
  { slug: 'pilot', name: 'Commercial Pilot', category: 'Hospitality & Trades', emoji: '✈️', short_hint: 'Fly aircraft around the world.' },
  { slug: 'merchant-navy-officer', name: 'Merchant Navy Officer', category: 'Hospitality & Trades', emoji: '🚢', short_hint: "Sail the world's oceans on cargo & passenger ships." },
  { slug: 'architect', name: 'Architect', category: 'Hospitality & Trades', emoji: '📐', short_hint: 'Design buildings people live, work, and play in.' },
  { slug: 'interior-designer', name: 'Interior Designer', category: 'Hospitality & Trades', emoji: '🛋️', short_hint: 'Make spaces beautiful and functional.' },
  { slug: 'fashion-designer', name: 'Fashion Designer', category: 'Hospitality & Trades', emoji: '👗', short_hint: 'Design clothes for runways or daily life.' },
  { slug: 'hotel-manager', name: 'Hotel Manager', category: 'Hospitality & Trades', emoji: '🏨', short_hint: 'Run hotels and luxury resorts.' },

  // Environment & Agriculture
  { slug: 'agronomist', name: 'Agronomist', category: 'Environment & Agriculture', emoji: '🌾', short_hint: 'Science of growing better crops.' },
  { slug: 'horticulturist', name: 'Horticulturist', category: 'Environment & Agriculture', emoji: '🌷', short_hint: 'Grow fruits, flowers, and vegetables as a science.' },
  { slug: 'conservation-biologist', name: 'Conservation Biologist', category: 'Environment & Agriculture', emoji: '🐘', short_hint: 'Protect endangered species and habitats.' },
  { slug: 'sustainability-consultant', name: 'Sustainability Consultant', category: 'Environment & Agriculture', emoji: '♻️', short_hint: 'Help businesses go green and stay profitable.' },

  // Emerging
  { slug: 'drone-pilot', name: 'Drone Pilot / Operator', category: 'Emerging', emoji: '🛸', short_hint: 'Fly drones for film, mapping, farms, deliveries.' },
  { slug: 'content-creator', name: 'Content Creator', category: 'Emerging', emoji: '📱', short_hint: 'Build a brand on YouTube, Instagram, podcasts.' },
  { slug: 'esports-athlete', name: 'E-sports Athlete', category: 'Emerging', emoji: '🕹️', short_hint: 'Play video games professionally.' },
  { slug: 'ethical-hacker', name: 'Ethical Hacker', category: 'Emerging', emoji: '🕵️', short_hint: 'Break into systems — with permission — to fix them.' },
];
