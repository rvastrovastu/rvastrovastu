#!/usr/bin/env python3
"""Builds the answer pages in guides/: short, plain explanations of the
things people search for (Rahu Kaal, Choghadiya, Manglik dosha, Sade Sati,
Kundli matching, Vastu for home, nakshatras, Panchang).

Each page answers the question in its first paragraph, then explains,
then answers the common follow-up questions. The facts follow the app's own
rules (lib/features/panchang, dosha, compatibility, vastu), so a page and
the app never disagree. Every page carries schema.org data (Article,
FAQPage, BreadcrumbList) for search engines and AI answer engines.

Run from the repository root after changing a guide:
    python3 tools/guide_pages.py
"""
import html
import json
import os

SITE = "https://www.rvastrovastu.com"
PLAY = "https://play.google.com/store/apps/details?id=com.rvastrovastu.app"
UPDATED = "2026-12-21"
OUT = "guides"

# ---------------------------------------------------------------- content

GUIDES = [
    {
        "slug": "rahu-kaal",
        "q": "What is Rahu Kaal?",
        "title": "Rahu Kaal today: what it is and how it is calculated",
        "nav": "Rahu Kaal",
        "desc": "Rahu Kaal is a daily period of about 90 minutes, one eighth of the daytime, that Vedic tradition avoids for new beginnings. How it is worked out for each weekday, and how to find it for your city.",
        "answer": "Rahu Kaal (Rahu Kalam) is one eighth of the daytime, from sunrise to sunset, that Vedic astrology avoids for starting anything new. Which eighth it is depends on the weekday: the 8th part on Sunday, the 2nd on Monday, the 7th on Tuesday, the 5th on Wednesday, the 6th on Thursday, the 4th on Friday and the 3rd on Saturday.",
        "body": """
<h2>How Rahu Kaal is calculated</h2>
<p>Take the time from sunrise to sunset where you are and divide it into eight equal parts. Each part is usually close to 90 minutes, longer in summer and shorter in winter. Rahu Kaal is one of those parts, chosen by the weekday:</p>
<div class="table"><table>
<thead><tr><th>Weekday</th><th>Part of the daytime</th><th>With a 6 AM to 6 PM day</th></tr></thead>
<tbody>
<tr><td>Monday</td><td>2nd eighth</td><td>7:30 AM to 9:00 AM</td></tr>
<tr><td>Tuesday</td><td>7th eighth</td><td>3:00 PM to 4:30 PM</td></tr>
<tr><td>Wednesday</td><td>5th eighth</td><td>12:00 PM to 1:30 PM</td></tr>
<tr><td>Thursday</td><td>6th eighth</td><td>1:30 PM to 3:00 PM</td></tr>
<tr><td>Friday</td><td>4th eighth</td><td>10:30 AM to 12:00 PM</td></tr>
<tr><td>Saturday</td><td>3rd eighth</td><td>9:00 AM to 10:30 AM</td></tr>
<tr><td>Sunday</td><td>8th eighth</td><td>4:30 PM to 6:00 PM</td></tr>
</tbody></table></div>
<p class="note">The last column is only an example. Real sunrise and sunset change every day and with your city, so the real times move too.</p>
<h2>Why the times differ from city to city</h2>
<p>Rahu Kaal follows your local sunrise and sunset, so a printed calendar made for another city, or for India, gives the wrong times where you live. In Dallas or London it can be off by many minutes from a Delhi calendar, and by more in winter.</p>
<h2>What to do, and not do, in Rahu Kaal</h2>
<p>Tradition avoids starting new things in Rahu Kaal: a business, a journey, a purchase, signing papers or a ceremony. Things already under way carry on as normal. Prayer, japa and worship of Rahu or Durga are considered fine at this time.</p>
<h2>Related periods: Yamaganda and Gulika</h2>
<p>Two other daytime eighths are also watched. Yamaganda falls on the 5th part on Sunday, 4th on Monday, 3rd on Tuesday, 2nd on Wednesday, 1st on Thursday, 7th on Friday and 6th on Saturday. Gulika (Gulika Kaal) falls on the 7th part on Sunday and one part earlier each day after, to the 1st on Saturday.</p>
""",
        "faqs": [
            ("How long is Rahu Kaal?", "One eighth of the time from sunrise to sunset, so usually about 90 minutes. It is longer on long summer days and shorter in winter."),
            ("Is Rahu Kaal the same everywhere?", "No. It is based on local sunrise and sunset, so it changes with your city and with the date."),
            ("Is there a Rahu Kaal at night?", "The usual Rahu Kaal is a daytime period only. Some traditions also count a night period, but daily panchangs list the daytime one."),
            ("Can I travel during Rahu Kaal?", "Tradition advises not to start a journey in Rahu Kaal. If you must, many people begin a little before it starts."),
        ],
        "app": ("See today's Rahu Kaal for your city", "app/#/muhurat"),
        "related": ["choghadiya", "panchang", "nakshatras"],
    },
    {
        "slug": "choghadiya",
        "q": "What is Choghadiya?",
        "title": "Choghadiya: good and bad times of the day explained",
        "nav": "Choghadiya",
        "desc": "Choghadiya splits the day and the night into eight parts each, named Amrit, Shubh, Labh, Char, Udveg, Rog and Kaal. Which are good, which to avoid, and how the order changes each weekday.",
        "answer": "Choghadiya divides the daytime (sunrise to sunset) and the night (sunset to the next sunrise) into eight equal parts each. Every part is one of seven kinds: Amrit, Shubh and Labh are good, Char (Chal) is neutral and fine for travel, and Udveg, Rog and Kaal are avoided for new work.",
        "body": """
<h2>The seven kinds of Choghadiya</h2>
<div class="table"><table>
<thead><tr><th>Choghadiya</th><th>Meaning</th><th>Good for</th></tr></thead>
<tbody>
<tr><td><b>Amrit</b></td><td>Nectar</td><td>Everything; the best of all</td></tr>
<tr><td><b>Shubh</b></td><td>Auspicious</td><td>Ceremonies, marriage talks, learning</td></tr>
<tr><td><b>Labh</b></td><td>Gain</td><td>Business, buying, starting studies</td></tr>
<tr><td><b>Char / Chal</b></td><td>Moving</td><td>Travel and work on the move; neutral otherwise</td></tr>
<tr><td><b>Udveg</b></td><td>Anxiety</td><td>Avoid for new work (fine for government work in some traditions)</td></tr>
<tr><td><b>Rog</b></td><td>Illness</td><td>Avoid for new work</td></tr>
<tr><td><b>Kaal</b></td><td>Loss</td><td>Avoid for new work</td></tr>
</tbody></table></div>
<h2>How the order works</h2>
<p>During the day the kinds follow a fixed cycle: Udveg, Char, Labh, Amrit, Kaal, Shubh, Rog, and round again. Only the starting point changes with the weekday:</p>
<div class="table"><table>
<thead><tr><th>Weekday</th><th>First daytime Choghadiya</th><th>First night Choghadiya</th></tr></thead>
<tbody>
<tr><td>Sunday</td><td>Udveg</td><td>Shubh</td></tr>
<tr><td>Monday</td><td>Amrit</td><td>Char</td></tr>
<tr><td>Tuesday</td><td>Rog</td><td>Kaal</td></tr>
<tr><td>Wednesday</td><td>Labh</td><td>Udveg</td></tr>
<tr><td>Thursday</td><td>Shubh</td><td>Amrit</td></tr>
<tr><td>Friday</td><td>Char</td><td>Rog</td></tr>
<tr><td>Saturday</td><td>Kaal</td><td>Labh</td></tr>
</tbody></table></div>
<p>At night the cycle is Shubh, Amrit, Char, Rog, Kaal, Labh, Udveg, starting from the weekday's first night Choghadiya.</p>
<h2>Why the times change every day</h2>
<p>Each part is one eighth of that day's daytime or night, so its length depends on local sunrise and sunset. A Choghadiya table printed for one city is wrong for another.</p>
""",
        "faqs": [
            ("How long is one Choghadiya?", "One eighth of the daytime or of the night, so about 90 minutes, changing with the season and your city."),
            ("Which Choghadiya is best?", "Amrit is the best. Shubh and Labh are also good. Char is fine for travel."),
            ("Is Choghadiya the same as Rahu Kaal?", "No. Rahu Kaal is one daytime eighth to avoid. Choghadiya names all sixteen parts of the day and night. Many people check both."),
            ("Does Choghadiya start at midnight?", "No. The day Choghadiyas start at local sunrise and the night ones at local sunset."),
        ],
        "app": ("See today's Choghadiya for your city", "app/#/muhurat"),
        "related": ["rahu-kaal", "panchang", "kundli-matching"],
    },
    {
        "slug": "manglik-dosha",
        "q": "What is Manglik dosha?",
        "title": "Manglik dosha: meaning, how to check and cancellation",
        "nav": "Manglik dosha",
        "desc": "Manglik (Mangal or Kuja) dosha comes from Mars in the 1st, 2nd, 4th, 7th, 8th or 12th house. How it is checked, when it is cancelled, and what it means for marriage matching.",
        "answer": "A person is called Manglik when Mars sits in the 1st, 2nd, 4th, 7th, 8th or 12th house of their birth chart. It is checked from the ascendant (Lagna), and often also from the Moon and from Venus. Many charts have it, and it is often cancelled by other placements, so it needs the full chart, not just one rule.",
        "body": """
<h2>How Manglik dosha is checked</h2>
<p>Count the houses from the reference point to Mars. If Mars is 1st, 2nd, 4th, 7th, 8th or 12th from it, the dosha applies from that point.</p>
<ul>
<li><b>From the Lagna (ascendant):</b> the strongest form.</li>
<li><b>From the Moon or from Venus:</b> a milder form that many matching guides also look at.</li>
</ul>
<h2>When it is cancelled</h2>
<p>Classical texts list many cancellations. Common ones are:</p>
<ul>
<li>Mars in its own sign (Aries or Scorpio) or exalted (Capricorn).</li>
<li>Jupiter with Mars, or aspecting Mars.</li>
<li>Both partners being Manglik, which is traditionally treated as balancing out.</li>
</ul>
<h2>What it means for marriage</h2>
<p>Manglik dosha is one input to Kundli matching, not a verdict. Families usually look at it together with the 36-point guna score and the rest of both charts. A Manglik result on its own is not a reason for fear.</p>
""",
        "faqs": [
            ("How common is Manglik dosha?", "Very common: with six of the twelve houses counting, a large share of charts show Mars in one of them from at least one reference point. That is why cancellations matter."),
            ("Does Manglik dosha end at age 28?", "This is a popular belief. Classical rules look at the chart itself, not an age, so check the full chart."),
            ("Can a Manglik marry a non-Manglik?", "Yes. Many matches go ahead after the full chart is checked, especially where the dosha is cancelled or mild."),
            ("Is the check done from the Moon or the ascendant?", "From the ascendant first. Many guides also check from the Moon and Venus and treat those as milder."),
        ],
        "app": ("Check your Manglik dosha free", "app/#/dosha"),
        "related": ["kundli-matching", "sade-sati", "nakshatras"],
    },
    {
        "slug": "sade-sati",
        "q": "What is Sade Sati?",
        "title": "Sade Sati: what it is and who has it now",
        "nav": "Sade Sati",
        "desc": "Sade Sati is the roughly seven-and-a-half-year period while Saturn passes the signs before, on and after your Moon sign. Who is in Sade Sati now, its three phases, and what it really means.",
        "answer": "Sade Sati is the time, about seven and a half years, while Saturn moves through the sign before your Moon sign, your Moon sign itself, and the sign after it. Saturn has been in Pisces (sidereal) since 30 March 2025 and moves into Aries on 3 June 2027, so right now Sade Sati is running for Moon signs Aquarius (last phase), Pisces (peak) and Aries (first phase).",
        "body": """
<h2>The three phases</h2>
<div class="table"><table>
<thead><tr><th>Phase</th><th>Saturn is in</th><th>About</th></tr></thead>
<tbody>
<tr><td>Rising (first)</td><td>The 12th sign from your Moon</td><td>2.5 years</td></tr>
<tr><td>Peak (second)</td><td>Your Moon sign</td><td>2.5 years</td></tr>
<tr><td>Setting (third)</td><td>The 2nd sign from your Moon</td><td>2.5 years</td></tr>
</tbody></table></div>
<h2>Saturn's coming sign changes</h2>
<p>Sidereal (Lahiri) positions, which Vedic astrology uses:</p>
<ul>
<li>30 March 2025: Saturn enters Pisces.</li>
<li>3 June 2027: Saturn enters Aries, then goes back into Pisces from 20 October 2027 to 24 February 2028, and stays in Aries after that.</li>
<li>8 August 2029: Saturn enters Taurus, returns to Aries from 5 October 2029 to 17 April 2030, then stays in Taurus.</li>
</ul>
<p>So when Saturn finally settles in Aries in 2028, Sade Sati ends for Aquarius and begins for Taurus.</p>
<h2>What Sade Sati really means</h2>
<p>Saturn is the planet of effort, patience and responsibility. Sade Sati often brings hard work, delays and lessons, but it is not a time of only bad luck: many people build careers and settle down in it. How it plays out depends on Saturn's strength in your chart and the dasha you are running.</p>
<h2>Commonly suggested remedies</h2>
<p>Simple, free practices are the usual advice: steady routine, service to elders and the needy, Hanuman Chalisa or Shani mantra on Saturdays, and lighting a sesame-oil lamp.</p>
""",
        "faqs": [
            ("Which Moon signs have Sade Sati now?", "Aquarius, Pisces and Aries, while Saturn is in Pisces (until it settles in Aries in 2028)."),
            ("Is Sade Sati counted from the Sun sign?", "No. It is counted from your Moon sign (rashi), which needs your birth date, time and place."),
            ("What is Dhaiya (Small Panoti)?", "The two-and-a-half years while Saturn is in the 4th or 8th sign from your Moon. It is watched like a shorter Sade Sati."),
            ("Is Sade Sati always bad?", "No. It brings work and lessons; with a strong Saturn or a good dasha it can be a time of real progress."),
        ],
        "app": ("Find out if you are in Sade Sati", "app/#/dosha"),
        "related": ["manglik-dosha", "nakshatras", "panchang"],
    },
    {
        "slug": "kundli-matching",
        "q": "How does Kundli matching work?",
        "title": "Kundli matching: the 36 gunas (Ashtakoot) explained",
        "nav": "Kundli matching",
        "desc": "Kundli matching (guna milan) scores a couple out of 36 across eight kootas, from Varna to Nadi. What each koota checks, what score is good, and why 18 is the traditional minimum.",
        "answer": "Kundli matching, or Ashtakoot guna milan, compares the Moon signs and nakshatras of two people across eight factors (kootas) worth 36 points in total. Traditionally 18 or more is acceptable, 24 or more is good, and Nadi and Bhakoot, the two heaviest kootas, get special attention.",
        "body": """
<h2>The eight kootas</h2>
<div class="table"><table>
<thead><tr><th>Koota</th><th>Points</th><th>What it looks at</th></tr></thead>
<tbody>
<tr><td>Varna</td><td>1</td><td>Spiritual and work temperament</td></tr>
<tr><td>Vashya</td><td>2</td><td>Mutual attraction and influence</td></tr>
<tr><td>Tara</td><td>3</td><td>Wellbeing, from the nakshatra count between the two</td></tr>
<tr><td>Yoni</td><td>4</td><td>Physical and intimate compatibility</td></tr>
<tr><td>Graha Maitri</td><td>5</td><td>Friendship between the Moon-sign lords</td></tr>
<tr><td>Gana</td><td>6</td><td>Nature: Deva, Manushya or Rakshasa</td></tr>
<tr><td>Bhakoot</td><td>7</td><td>Moon signs' positions from each other: family, money, love</td></tr>
<tr><td>Nadi</td><td>8</td><td>Health and children; the same Nadi scores 0</td></tr>
</tbody></table></div>
<h2>What score is good?</h2>
<ul>
<li><b>Below 18:</b> traditionally not recommended without a closer look at both charts.</li>
<li><b>18 to 24:</b> acceptable.</li>
<li><b>24 to 32:</b> good.</li>
<li><b>Above 32:</b> very good, though a high score never replaces checking the full charts.</li>
</ul>
<h2>Beyond the score</h2>
<p>Astrologers also look at Manglik dosha in both charts, Nadi and Bhakoot dosha and their cancellations, and each person's dasha. The score is a starting point for a conversation, not a final answer.</p>
""",
        "faqs": [
            ("How many gunas should match for marriage?", "Traditionally 18 or more out of 36. 24 or more is considered good."),
            ("What is Nadi dosha?", "When both people have the same Nadi, the Nadi koota scores 0 of 8. It has known cancellations, such as different Moon signs or nakshatra lords in some cases."),
            ("Does matching use the Moon sign or the Sun sign?", "The Moon sign and the Moon's nakshatra, so birth time and place matter."),
            ("Can matching be done without birth time?", "Roughly, from the nakshatra if it is known, but an exact birth time gives a reliable result."),
        ],
        "app": ("Match two Kundlis free", "app/#/compatibility"),
        "related": ["manglik-dosha", "nakshatras", "sade-sati"],
    },
    {
        "slug": "vastu-for-home",
        "q": "What is the best direction for each room in Vastu?",
        "title": "Vastu for home: the best direction for each room",
        "nav": "Vastu for home",
        "desc": "A simple Vastu Shastra guide to the best direction for the kitchen, master bedroom, pooja room, living room, toilet and entrance, with the 16 Vastu zones and easy fixes for an existing home.",
        "answer": "In Vastu Shastra the north-east is kept light and sacred (best for the pooja room), the south-east is the fire corner (best for the kitchen), the south-west is the heaviest and most stable zone (best for the master bedroom), and the north-west suits guests and movement. Toilets go to the south or west side, never the north-east.",
        "body": """
<h2>Best direction for each room</h2>
<div class="table"><table>
<thead><tr><th>Room</th><th>Best zones</th><th>Avoid</th></tr></thead>
<tbody>
<tr><td>Pooja room</td><td>North-east, north, east</td><td>South, south-west, south-east</td></tr>
<tr><td>Kitchen</td><td>South-east</td><td>North-east, north, south-west, centre</td></tr>
<tr><td>Master bedroom</td><td>South-west, south</td><td>North-east, south-east, centre</td></tr>
<tr><td>Children's room</td><td>West, north-west, east</td><td>South-east, centre</td></tr>
<tr><td>Guest room</td><td>North-west</td><td>South-west, north-east</td></tr>
<tr><td>Living room</td><td>North, north-east, east, north-west</td><td>South-west</td></tr>
<tr><td>Study</td><td>East, north-east, north</td><td>South-west</td></tr>
<tr><td>Toilet</td><td>South, south of south-west, west of north-west</td><td>North-east, north, east, south-east, south-west, centre</td></tr>
<tr><td>Staircase</td><td>South, south-west, west</td><td>North-east, north, east, centre</td></tr>
<tr><td>Underground water tank</td><td>North, north-east, east</td><td>South-east, south, south-west</td></tr>
</tbody></table></div>
<h2>The entrance</h2>
<p>Vastu divides each side of the house into 8 entrance positions (padas), 32 in all. Some are favourable and some are not on every side, so a north- or west-facing home can be good or poor depending on exactly where the door is. Measuring the door's position matters more than the facing alone.</p>
<h2>The 16 zones</h2>
<p>Modern Vastu splits the plan into 16 zones around the centre (the Brahmasthan): N, NNE, NE, ENE, E, ESE, SE, SSE, S, SSW, SW, WSW, W, WNW, NW and NNW. The centre should stay open and uncluttered.</p>
<h2>Simple fixes for an existing home</h2>
<ul>
<li>Keep the north-east clean, light and free of heavy furniture.</li>
<li>Keep heavy storage and wardrobes in the south-west.</li>
<li>If the kitchen cannot move, cook facing east.</li>
<li>Keep the toilet door closed and the space clean and well ventilated.</li>
</ul>
""",
        "faqs": [
            ("Which direction is best for the main door?", "It depends on the exact position (pada) of the door on its side, not only the facing. East and north have the most favourable padas, but each side has good and poor ones."),
            ("Is a south-facing house bad in Vastu?", "No. A south-facing house is fine when the entrance is in a favourable pada and the rooms are placed well."),
            ("Where should the pooja room be?", "In the north-east, or else the north or east."),
            ("Which direction should I sleep in?", "Head towards the south (or east) is the usual Vastu advice; avoid the head to the north."),
        ],
        "app": ("Score your house plan with the Vastu tool", "app/#/vastu"),
        "related": ["panchang", "rahu-kaal", "nakshatras"],
    },
    {
        "slug": "nakshatras",
        "q": "What are the 27 nakshatras?",
        "title": "The 27 nakshatras: list with ruling planets",
        "nav": "27 nakshatras",
        "desc": "All 27 nakshatras (lunar mansions) of Vedic astrology in order, with their ruling planets and zodiac range, how your birth nakshatra is found, and why it matters.",
        "answer": "Nakshatras are the 27 equal parts of the zodiac, each 13°20′ wide, that the Moon passes through in about a month. Your birth nakshatra (janma nakshatra) is where the Moon was when you were born. It sets your Vimshottari dasha, your name syllables and your Kundli matching.",
        "body": """
<h2>All 27 nakshatras</h2>
<p>The ruling planets repeat in a fixed order: Ketu, Venus, Sun, Moon, Mars, Rahu, Jupiter, Saturn, Mercury.</p>
__NAKSHATRA_TABLE__
<h2>How your nakshatra is found</h2>
<p>It needs the Moon's exact sidereal position at your birth, so you need your date, time and place of birth. The Moon moves through a nakshatra in about a day, so a few hours can change it.</p>
<h2>Why it matters</h2>
<ul>
<li><b>Dasha:</b> the ruler of your birth nakshatra starts your Vimshottari dasha sequence.</li>
<li><b>Matching:</b> Tara, Yoni, Gana and Nadi in Kundli matching come from the nakshatras.</li>
<li><b>Names:</b> each of the four padas has a traditional starting syllable for a baby's name.</li>
<li><b>Daily guidance:</b> the day's nakshatra counted from yours (Tara Bala) shows how the day supports you.</li>
</ul>
""",
        "faqs": [
            ("How many nakshatras are there?", "27 in the usual system. Some traditions add a 28th, Abhijit, used for muhurat."),
            ("What is a nakshatra pada?", "Each nakshatra has four quarters (padas) of 3°20′. The pada fixes your navamsha sign and naming syllable."),
            ("Is the nakshatra the same as the rashi?", "No. A rashi (Moon sign) is 30°; a nakshatra is 13°20′. Each rashi holds two and a quarter nakshatras."),
            ("Can I find my nakshatra without birth time?", "Only roughly. The Moon changes nakshatra about once a day, so the birth time often decides it."),
        ],
        "app": ("Find your nakshatra free", "app/#/kundali"),
        "related": ["kundli-matching", "panchang", "sade-sati"],
    },
    {
        "slug": "panchang",
        "q": "What is a Panchang?",
        "title": "Panchang: the five limbs of the Hindu calendar explained",
        "nav": "Panchang",
        "desc": "Panchang means five limbs: tithi, vara, nakshatra, yoga and karana. What each one is, how they are calculated, and why your local Panchang differs from one made in India.",
        "answer": "A Panchang is the Hindu almanac for a day. Its five limbs (pancha anga) are the tithi (lunar day), vara (weekday), nakshatra (the Moon's lunar mansion), yoga (a Sun-Moon combination) and karana (half a tithi). Together with sunrise, Rahu Kaal and muhurat, they guide festivals, fasts and good times.",
        "body": """
<h2>The five limbs</h2>
<div class="table"><table>
<thead><tr><th>Limb</th><th>What it is</th><th>How many</th></tr></thead>
<tbody>
<tr><td>Tithi</td><td>Each 12° the Moon gains on the Sun</td><td>30 in a lunar month (15 Shukla, 15 Krishna)</td></tr>
<tr><td>Vara</td><td>Weekday, from sunrise to sunrise</td><td>7</td></tr>
<tr><td>Nakshatra</td><td>The Moon's 13°20′ lunar mansion</td><td>27</td></tr>
<tr><td>Yoga</td><td>Sun and Moon longitudes added, in 13°20′ steps</td><td>27</td></tr>
<tr><td>Karana</td><td>Half a tithi</td><td>11 kinds, 60 in a month</td></tr>
</tbody></table></div>
<h2>Why your Panchang depends on where you live</h2>
<p>A tithi starts at the same moment worldwide, but that moment falls on a different local time, and sometimes a different date, in each city. Festivals are usually kept by the tithi at local sunrise (or at evening for Diwali), so a family in the USA, UK or Australia can rightly keep a festival on a different day from relatives in India. Our <a href="../cities/dallas.html">city pages</a> show examples.</p>
<h2>What else a daily Panchang shows</h2>
<ul>
<li>Sunrise, sunset, moonrise and moonset.</li>
<li>Rahu Kaal, Yamaganda and Gulika: daytime periods to avoid for new work.</li>
<li>Abhijit muhurat (the 8th of 15 daytime muhurtas) and Choghadiya.</li>
<li>Festivals and fasts such as Ekadashi, Purnima and Amavasya.</li>
</ul>
""",
        "faqs": [
            ("What is a tithi?", "A lunar day: the time the Moon takes to gain 12° on the Sun. It can be shorter or longer than a solar day."),
            ("What are amanta and purnimanta months?", "In amanta (used in much of south and west India) a month ends at Amavasya; in purnimanta (north India) it ends at Purnima. Festival dates agree; only month names around them differ."),
            ("Why is Ekadashi on a different day in the USA?", "Because the tithi at local sunrise differs from India's. Always use a Panchang for your own city."),
            ("Is the Hindu day from midnight to midnight?", "No. The Vedic day (vara) runs from sunrise to the next sunrise."),
        ],
        "app": ("Open today's Panchang for your city", "app/#/muhurat"),
        "related": ["rahu-kaal", "choghadiya", "nakshatras"],
    },
]

NAKSHATRAS = [
    "Ashwini", "Bharani", "Krittika", "Rohini", "Mrigashira", "Ardra",
    "Punarvasu", "Pushya", "Ashlesha", "Magha", "Purva Phalguni",
    "Uttara Phalguni", "Hasta", "Chitra", "Swati", "Vishakha", "Anuradha",
    "Jyeshtha", "Mula", "Purva Ashadha", "Uttara Ashadha", "Shravana",
    "Dhanishta", "Shatabhisha", "Purva Bhadrapada", "Uttara Bhadrapada",
    "Revati",
]
LORDS = ["Ketu", "Venus", "Sun", "Moon", "Mars", "Rahu", "Jupiter",
         "Saturn", "Mercury"]
SIGNS = ["Aries", "Taurus", "Gemini", "Cancer", "Leo", "Virgo", "Libra",
         "Scorpio", "Sagittarius", "Capricorn", "Aquarius", "Pisces"]


def deg(minutes_total):
    """Zodiac position in arc-minutes -> 'Sign 13°20′'."""
    sign, rest = divmod(minutes_total, 1800)
    d, m = divmod(rest, 60)
    return f"{SIGNS[sign % 12]} {d}°{m:02d}′"


def nakshatra_table():
    rows = []
    for i, name in enumerate(NAKSHATRAS):
        start, end = i * 800, (i + 1) * 800
        end_txt = deg(end) if end % 1800 else f"{SIGNS[(end // 1800 - 1) % 12]} 30°00′"
        rows.append(
            f"<tr><td>{i + 1}</td><td><b>{name}</b></td>"
            f"<td>{LORDS[i % 9]}</td><td>{deg(start)} to {end_txt}</td></tr>"
        )
    return ('<div class="table"><table><thead><tr><th>#</th><th>Nakshatra</th>'
            '<th>Ruling planet</th><th>Sidereal span</th></tr></thead><tbody>'
            + "".join(rows) + "</tbody></table></div>")


# ---------------------------------------------------------------- pages

CSS = open(os.path.join(os.path.dirname(__file__), "city_page.css")).read()
EXTRA_CSS = """
.answer{background:var(--card);border:1px solid var(--gold);border-radius:14px;padding:16px 18px;font-size:1.06rem}
.faq h3{font-size:1.05rem;margin:18px 0 4px;color:var(--fg)}
.faq p{margin:0}
ul{padding-left:22px}
.related a{display:inline-block;margin:0 14px 6px 0}
.byline{color:var(--muted);font-size:.9rem;margin:0 0 16px}
.grid{display:grid;grid-template-columns:repeat(auto-fit,minmax(240px,1fr));gap:12px;padding:0;list-style:none}
.grid li{background:var(--card);border:1px solid var(--line);border-radius:12px;padding:14px}
.grid a{font-weight:700;text-decoration:none}
"""


def ld(obj):
    return json.dumps(obj, ensure_ascii=False, separators=(",", ":")).replace("</", "<\\/")


def head(title, desc, url, schema, og_type="article"):
    t, d = html.escape(title), html.escape(desc)
    return f"""<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>{t} | RV Astro Vastu</title>
<meta name="description" content="{d}">
<link rel="canonical" href="{url}">
<meta property="og:type" content="{og_type}">
<meta property="og:site_name" content="RV Astro Vastu">
<meta property="og:title" content="{t}">
<meta property="og:description" content="{d}">
<meta property="og:url" content="{url}">
<meta property="og:image" content="{SITE}/assets/site/og-image.png">
<meta name="twitter:card" content="summary_large_image">
<meta name="theme-color" content="#0d1033">
<script type="application/ld+json">{ld(schema)}</script>
<style>{CSS}{EXTRA_CSS}</style>
</head>
<body>
<main>
"""


FOOT = f"""<footer>
<a href="../">RV Astro Vastu</a>
<a href="./">All guides</a>
<a href="../legal/privacy.html">Privacy</a>
<a href="../legal/terms.html">Terms</a>
<a href="mailto:rvastrovastu@gmail.com">rvastrovastu@gmail.com</a>
</footer>
</main>
</body>
</html>
"""

ORG = {"@type": "Organization", "@id": f"{SITE}/#org", "name": "RV Astro Vastu",
       "url": f"{SITE}/", "logo": f"{SITE}/assets/images/logo.png"}


def guide_page(g, by_slug):
    url = f"{SITE}/guides/{g['slug']}.html"
    body = g["body"].replace("__NAKSHATRA_TABLE__", nakshatra_table())
    faq = "".join(
        f"<h3>{html.escape(q)}</h3><p>{html.escape(a)}</p>" for q, a in g["faqs"]
    )
    related = " ".join(
        f'<a href="{s}.html">{html.escape(by_slug[s]["nav"])}</a>' for s in g["related"]
    )
    schema = {
        "@context": "https://schema.org",
        "@graph": [
            {
                "@type": "Article",
                "headline": g["title"],
                "description": g["desc"],
                "url": url,
                "mainEntityOfPage": url,
                "inLanguage": "en",
                "datePublished": UPDATED,
                "dateModified": UPDATED,
                "author": {"@id": f"{SITE}/#org"},
                "publisher": {"@id": f"{SITE}/#org"},
                "image": f"{SITE}/assets/site/og-image.png",
                "about": g["nav"],
            },
            {
                "@type": "FAQPage",
                "mainEntity": [
                    {"@type": "Question", "name": q,
                     "acceptedAnswer": {"@type": "Answer", "text": a}}
                    for q, a in [(g["q"], g["answer"])] + g["faqs"]
                ],
            },
            {
                "@type": "BreadcrumbList",
                "itemListElement": [
                    {"@type": "ListItem", "position": 1, "name": "RV Astro Vastu", "item": f"{SITE}/"},
                    {"@type": "ListItem", "position": 2, "name": "Guides", "item": f"{SITE}/guides/"},
                    {"@type": "ListItem", "position": 3, "name": g["nav"], "item": url},
                ],
            },
            ORG,
        ],
    }
    cta_text, cta_href = g["app"]
    return head(g["title"], g["desc"], url, schema) + f"""<p class="crumb"><a href="../">RV Astro Vastu</a> › <a href="./">Guides</a> › {html.escape(g['nav'])}</p>
<h1>{html.escape(g['title'])}</h1>
<p class="byline">By the RV Astro Vastu team · Updated 21 December 2026</p>
<p class="answer">{html.escape(g['answer'])}</p>
{body}
<p class="center" style="margin:28px 0"><a class="cta" href="../{cta_href}">{html.escape(cta_text)}</a></p>
<p class="note center">Free in the web app, or <a href="{PLAY}">get it on Google Play</a>. Calculated for your own city, in 11 languages.</p>
<section class="faq">
<h2>Frequently asked questions</h2>
{faq}
</section>
<h2>Related guides</h2>
<p class="related">{related}</p>
""" + FOOT


def index_page():
    url = f"{SITE}/guides/"
    items = "".join(
        f'<li><a href="{g["slug"]}.html">{html.escape(g["nav"])}</a><br>'
        f'<span class="note">{html.escape(g["desc"])}</span></li>'
        for g in GUIDES
    )
    schema = {
        "@context": "https://schema.org",
        "@graph": [
            {
                "@type": "CollectionPage",
                "name": "Vedic astrology and Vastu guides",
                "url": url,
                "description": "Plain answers on Rahu Kaal, Choghadiya, Manglik dosha, Sade Sati, Kundli matching, Vastu, nakshatras and the Panchang.",
                "hasPart": [{"@type": "Article", "headline": g["title"],
                             "url": f"{SITE}/guides/{g['slug']}.html"} for g in GUIDES],
            },
            ORG,
        ],
    }
    return head(
        "Vedic astrology and Vastu guides",
        "Plain, accurate answers on Rahu Kaal, Choghadiya, Manglik dosha, Sade Sati, Kundli matching, Vastu for home, the 27 nakshatras and the Panchang.",
        url, schema, og_type="website",
    ) + f"""<p class="crumb"><a href="../">RV Astro Vastu</a> › Guides</p>
<h1>Vedic astrology and Vastu guides</h1>
<p class="lead">Plain answers to the questions families ask most, written to match how the RV Astro Vastu app calculates. No fear, no jargon.</p>
<ul class="grid">{items}</ul>
<h2>Hindu calendar for your city</h2>
<p class="links"><a href="../cities/new-york.html">New York</a> · <a href="../cities/dallas.html">Dallas</a> · <a href="../cities/houston.html">Houston</a> · <a href="../cities/chicago.html">Chicago</a> · <a href="../cities/bay-area.html">Bay Area</a> · <a href="../cities/toronto.html">Toronto</a> · <a href="../cities/london.html">London</a> · <a href="../cities/sydney.html">Sydney</a> · <a href="../cities/dubai.html">Dubai</a> · <a href="../cities/singapore.html">Singapore</a></p>
""" + FOOT


def main():
    os.makedirs(OUT, exist_ok=True)
    by_slug = {g["slug"]: g for g in GUIDES}
    for g in GUIDES:
        with open(os.path.join(OUT, f"{g['slug']}.html"), "w") as f:
            f.write(guide_page(g, by_slug))
    with open(os.path.join(OUT, "index.html"), "w") as f:
        f.write(index_page())
    print(f"wrote {len(GUIDES) + 1} pages to {OUT}/")


if __name__ == "__main__":
    main()
