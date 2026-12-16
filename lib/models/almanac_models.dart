import 'package:flutter/material.dart';

enum AlmanacCategory { leafyGreens, diseases, deficiencies, hydroponicTips }

extension AlmanacCategoryX on AlmanacCategory {
  String get label {
    switch (this) {
      case AlmanacCategory.leafyGreens:
        return 'Leafy Greens';
      case AlmanacCategory.diseases:
        return 'Diseases';
      case AlmanacCategory.deficiencies:
        return 'Deficiencies';
      case AlmanacCategory.hydroponicTips:
        return 'Hydro Tips';
    }
  }
}

/// Searchable encyclopedia entry in the HydroSage Almanac.
class AlmanacEntry {
  final String id;
  final AlmanacCategory category;
  final String title;
  final String subtitle;
  final String summary;
  final String definition;
  final String causeOrTargetTitle;
  final String causeOrTargetBody;
  final List<String> actionSteps;
  final IconData icon;
  final Color accentColor;

  const AlmanacEntry({
    required this.id,
    required this.category,
    required this.title,
    required this.subtitle,
    required this.summary,
    required this.definition,
    required this.causeOrTargetTitle,
    required this.causeOrTargetBody,
    required this.actionSteps,
    required this.icon,
    required this.accentColor,
  });
}

/// 3D geometric shape type for the interactive IoT component close-up viewer.
enum IotComponentShape {
  esp32Controller,
  phProbe,
  ecProbe,
  waterTempProbe,
  dosingPumpBank,
  submersiblePump,
  ledGrowBar,
  ultrasonicLevel,
}

/// Physical IoT & Hydroponic component rendered in the 3D System & Path Simulator.
class IotComponentNode {
  final String id;
  final String name;
  final String shortLabel;
  final IotComponentShape shape;
  final Color color;
  final String wiringOrTubingPath;
  final String beginnerRole;
  final String maintenanceTip;
  // Coordinates in local 3D rack space: x [-1..1], y [-1..1] (up is -y), z [-1..1]
  final List<double> pos3d;
  final List<List<double>> pathFromHub3d;

  const IotComponentNode({
    required this.id,
    required this.name,
    required this.shortLabel,
    required this.shape,
    required this.color,
    required this.wiringOrTubingPath,
    required this.beginnerRole,
    required this.maintenanceTip,
    required this.pos3d,
    required this.pathFromHub3d,
  });
}

class AlmanacCatalog {
  AlmanacCatalog._();

  static const List<AlmanacEntry> entries = [
    // 7 Leafy Greens
    AlmanacEntry(
      id: 'al_lettuce',
      category: AlmanacCategory.leafyGreens,
      title: 'Lettuce',
      subtitle: 'Lactuca sativa • 28-Day Cycle',
      summary: 'Crisp, fast-growing salad green loved by beginners in NFT channels.',
      definition:
          'Lettuce is a cool-weather leafy vegetable that forms tender green rosettes. It thrives in flowing nutrient water because its compact roots absorb water and minerals quickly.',
      causeOrTargetTitle: 'Ideal Water & Room Targets',
      causeOrTargetBody:
          'Water pH: 5.8 – 6.2  •  Plant Food (EC): 1.2 – 1.6 mS/cm  •  Water Temp: 18 – 21 °C  •  Light: 16 hrs/day',
      actionSteps: [
        'Keep water cool so leaves stay sweet instead of turning bitter.',
        'Use a gentle fan across the tops of heads to prevent brown leaf-tip burn.',
        'Harvest in the morning when leaves feel crisp and full of water.',
      ],
      icon: Icons.spa_rounded,
      accentColor: Color(0xFF22C55E),
    ),
    AlmanacEntry(
      id: 'al_bok_choy',
      category: AlmanacCategory.leafyGreens,
      title: 'Bok Choy',
      subtitle: 'Brassica rapa subsp. chinensis • 30-Day Cycle',
      summary: 'Crunchy white stalks and glossy dark green leaves with quick growth.',
      definition:
          'Bok Choy (pak choi) is a leafy Asian green featuring thick, juicy stems and spoon-shaped leaves. It drinks nutrient solution rapidly during week 3 and week 4.',
      causeOrTargetTitle: 'Ideal Water & Room Targets',
      causeOrTargetBody:
          'Water pH: 6.0 – 6.5  •  Plant Food (EC): 1.5 – 2.0 mS/cm  •  Water Temp: 18 – 22 °C  •  Light: 14 hrs/day',
      actionSteps: [
        'Check reservoir level often during Stage 3 because broad leaves drink fast.',
        'Leave enough space between net cups so thick stalks can widen cleanly.',
        'Keep plant food steady (EC 1.5–2.0) to support crunchy stems.',
      ],
      icon: Icons.eco_rounded,
      accentColor: Color(0xFF16A34A),
    ),
    AlmanacEntry(
      id: 'al_spinach',
      category: AlmanacCategory.leafyGreens,
      title: 'Spinach',
      subtitle: 'Spinacia oleracea • 26-Day Cycle',
      summary: 'Deep green, iron-rich leaves that prefer cool, bubbly water.',
      definition:
          'Spinach is a nutrient-dense leafy crop with smooth or crinkled emerald leaves. In hydroponics, spinach loves plenty of dissolved oxygen bubbles around its roots.',
      causeOrTargetTitle: 'Ideal Water & Room Targets',
      causeOrTargetBody:
          'Water pH: 6.0 – 6.6  •  Plant Food (EC): 1.4 – 1.8 mS/cm  •  Water Temp: 16 – 20 °C  •  Light: 13 hrs/day',
      actionSteps: [
        'Keep an air stone bubbling strongly inside the tank so roots stay healthy white.',
        'Avoid letting water get warmer than 21 °C.',
        'Pick outer leaves first if you want multiple mini-harvests.',
      ],
      icon: Icons.grass_rounded,
      accentColor: Color(0xFF15803D),
    ),
    AlmanacEntry(
      id: 'al_kale',
      category: AlmanacCategory.leafyGreens,
      title: 'Kale',
      subtitle: 'Brassica oleracea • 35-Day Cycle',
      summary: 'Hardy curly leafy green great for continuous leaf harvesting.',
      definition:
          'Kale grows sturdy upright stems with textured dark green leaves packed with vitamins. It tolerates slight temperature swings better than delicate lettuce.',
      causeOrTargetTitle: 'Ideal Water & Room Targets',
      causeOrTargetBody:
          'Water pH: 5.8 – 6.4  •  Plant Food (EC): 1.6 – 2.2 mS/cm  •  Water Temp: 18 – 21 °C  •  Light: 15 hrs/day',
      actionSteps: [
        'Trim bottom leaves once palm-sized so top leaves receive full grow light.',
        'Support taller stems gently if the plant leans in small net cups.',
      ],
      icon: Icons.park_rounded,
      accentColor: Color(0xFF059669),
    ),
    AlmanacEntry(
      id: 'al_swiss_chard',
      category: AlmanacCategory.leafyGreens,
      title: 'Swiss Chard',
      subtitle: 'Beta vulgaris • 34-Day Cycle',
      summary: 'Broad glossy leaves with bright colorful stalks tolerant of warmer rooms.',
      definition:
          'Swiss Chard is a hardy leafy green known for vibrant red, gold, or white stems and tender wide blades that keep producing after outer stalks are snipped.',
      causeOrTargetTitle: 'Ideal Water & Room Targets',
      causeOrTargetBody:
          'Water pH: 6.0 – 6.5  •  Plant Food (EC): 1.6 – 2.1 mS/cm  •  Water Temp: 18 – 22 °C  •  Light: 14 hrs/day',
      actionSteps: [
        'Harvest outer stalks close to the base while leaving center baby leaves.',
        'Keep EC steady around 1.8 mS/cm for bright stem color.',
      ],
      icon: Icons.local_florist_rounded,
      accentColor: Color(0xFF10B981),
    ),
    AlmanacEntry(
      id: 'al_arugula',
      category: AlmanacCategory.leafyGreens,
      title: 'Arugula',
      subtitle: 'Eruca vesicaria • 22-Day Cycle',
      summary: 'Peppery salad green with the fastest harvest turnaround.',
      definition:
          'Arugula (rocket) is a fast-sprouting leafy herb-like salad green with deeply notched leaves and a mild peppery bite.',
      causeOrTargetTitle: 'Ideal Water & Room Targets',
      causeOrTargetBody:
          'Water pH: 6.0 – 6.5  •  Plant Food (EC): 1.2 – 1.6 mS/cm  •  Water Temp: 17 – 21 °C  •  Light: 14 hrs/day',
      actionSteps: [
        'Keep light and temperature moderate so flavor stays mildly nutty, not overly spicy.',
        'Harvest before flower stalks appear around week 4.',
      ],
      icon: Icons.energy_savings_leaf_rounded,
      accentColor: Color(0xFF22C55E),
    ),
    AlmanacEntry(
      id: 'al_mustard',
      category: AlmanacCategory.leafyGreens,
      title: 'Mustard Greens',
      subtitle: 'Brassica juncea • 28-Day Cycle',
      summary: 'Zesty, fast-expanding broad greens suited to bright NFT gullies.',
      definition:
          'Mustard Greens produce wide, ruffled leaves with a bold tangy flavor. They grow rapidly in well-lit indoor racks with steady Calcium and Nitrogen.',
      causeOrTargetTitle: 'Ideal Water & Room Targets',
      causeOrTargetBody:
          'Water pH: 6.0 – 6.5  •  Plant Food (EC): 1.4 – 1.9 mS/cm  •  Water Temp: 18 – 22 °C  •  Light: 14 hrs/day',
      actionSteps: [
        'Space plants at least 20 cm apart so large ruffled leaves get airflow.',
        'Keep pH between 6.0 and 6.5 for lush green color.',
      ],
      icon: Icons.nature_rounded,
      accentColor: Color(0xFF4ADE80),
    ),

    // Diseases
    AlmanacEntry(
      id: 'dis_fungal_spot',
      category: AlmanacCategory.diseases,
      title: 'Fungal Leaf Spot',
      subtitle: 'Pathogenic Spot • High Humidity Trigger',
      summary: 'Small round brown or dark dead spots scattered across leaf blades.',
      definition:
          'Fungal or bacterial leaf spots form when tiny water droplets sit on warm leaves in still air, allowing spores or bacteria to enter leaf pores.',
      causeOrTargetTitle: 'Why It Happens',
      causeOrTargetBody:
          'High room humidity (>78%), crowded leaves touching each other, or water splashing onto leaves instead of staying inside the channel.',
      actionSteps: [
        'Snip off spotted leaves carefully with clean scissors so spots do not spread.',
        'Stop misting leaves directly and keep leaf surfaces completely dry.',
        'Turn on an oscillating fan and bring room humidity below 70%.',
      ],
      icon: Icons.coronavirus_outlined,
      accentColor: Color(0xFFEF4444),
    ),
    AlmanacEntry(
      id: 'dis_mildew',
      category: AlmanacCategory.diseases,
      title: 'Downy / Powdery Mildew',
      subtitle: 'Damp Canopy Mold • Cool & Humid Air',
      summary: 'White powdery dust or pale angular patches with fuzzy underside growth.',
      definition:
          'Mildew is a fast-spreading fungus/oomycete that shows up when cool nights meet damp, stagnant air inside dense plant canopies.',
      causeOrTargetTitle: 'Why It Happens',
      causeOrTargetBody:
          'Prolonged damp air (>85% humidity), cool night temperatures, and weak ventilation between plant rows.',
      actionSteps: [
        'Remove heavily coated leaves right away and dispose of them sealed.',
        'Run an exhaust fan or dehumidifier to keep humidity under 68%.',
        'Sanitize empty channels thoroughly with diluted food-grade peroxide between batches.',
      ],
      icon: Icons.blur_on_rounded,
      accentColor: Color(0xFF38BDF8),
    ),
    AlmanacEntry(
      id: 'dis_root_rot',
      category: AlmanacCategory.diseases,
      title: 'Root Rot (Pythium)',
      subtitle: 'Root-Zone Disease • Warm Low-Oxygen Water',
      summary: 'Roots turn slimy brown and smelly, causing leaves to droop even in water.',
      definition:
          'Healthy hydroponic roots look crisp white or light cream. Root rot happens when warm, stagnant water runs out of dissolved oxygen and lets Pythium mold attack roots.',
      causeOrTargetTitle: 'Why It Happens',
      causeOrTargetBody:
          'Water temperature rising above 24 °C, failed air stone/pump, or light leaking into the clear reservoir growing algae.',
      actionSteps: [
        'Keep the tank covered completely light-tight to block algae.',
        'Keep water cool (18–21 °C) and verify the air diffuser is bubbling 24/7.',
        'Drain and rinse the tank immediately if roots smell sour or turn mushy brown.',
      ],
      icon: Icons.water_damage_outlined,
      accentColor: Color(0xFFF97316),
    ),

    // Deficiencies
    AlmanacEntry(
      id: 'def_nitrogen',
      category: AlmanacCategory.deficiencies,
      title: 'Nitrogen Deficiency',
      subtitle: 'Nutrient Shortage • Older Leaves Turn Pale',
      summary: 'Bottom older leaves fade evenly to pale yellow-green and growth slows down.',
      definition:
          'Nitrogen builds green chlorophyll and new stems. When the water runs low on Nitrogen, the plant moves it from old bottom leaves up to baby center leaves.',
      causeOrTargetTitle: 'How to Spot & Cause',
      causeOrTargetBody:
          'Low plant food strength (EC below target) or water that has not been topped up with balanced nutrients for over 1–2 weeks.',
      actionSteps: [
        'Check Tank Stats EC reading and compare against your crop target.',
        'Open Controls and add a small measured dose of Nutrient A (after checking pH).',
        'Do a 50% fresh water + nutrient change if the reservoir is over 2 weeks old.',
      ],
      icon: Icons.grain_rounded,
      accentColor: Color(0xFFEAB308),
    ),
    AlmanacEntry(
      id: 'def_calcium_tipburn',
      category: AlmanacCategory.deficiencies,
      title: 'Calcium Tipburn',
      subtitle: 'Airflow / Transpiration Issue • Brown Inner Tips',
      summary: 'Tips of new baby inner leaves curl and turn crispy brown.',
      definition:
          'Tipburn is not usually a shortage of Calcium in the bottle—it happens when stagnant air stops inner leaves from evaporating water, so Calcium cannot travel up to the leaf tips.',
      causeOrTargetTitle: 'Why It Happens',
      causeOrTargetBody:
          'Still air around the canopy, high humidity (>78%), or grow lights too intense for air movement.',
      actionSteps: [
        'Point a gentle fan softly across the tops of the plants.',
        'Lower humidity closer to 60–65%.',
        'Avoid raising EC higher than your crop recommendation.',
      ],
      icon: Icons.wb_twilight_rounded,
      accentColor: Color(0xFFEF4444),
    ),
    AlmanacEntry(
      id: 'def_potassium',
      category: AlmanacCategory.deficiencies,
      title: 'Potassium Deficiency',
      subtitle: 'Nutrient Shortage • Scorched Outer Edges',
      summary: 'Outer edges of mature leaves turn yellow then crispy brown like scorched paper.',
      definition:
          'Potassium regulates water movement inside plant cells and keeps leaf edges firm and disease-resistant.',
      causeOrTargetTitle: 'How to Spot & Cause',
      causeOrTargetBody:
          'Depleted Nutrient B during rapid mid-to-late canopy expansion, or root uptake stress from extreme pH.',
      actionSteps: [
        'Verify tank pH is within 5.8 – 6.5 so roots can absorb potassium.',
        'Add a small measured dose of Nutrient B in Controls.',
      ],
      icon: Icons.local_fire_department_outlined,
      accentColor: Color(0xFFF97316),
    ),
    AlmanacEntry(
      id: 'def_iron_chlorosis',
      category: AlmanacCategory.deficiencies,
      title: 'Iron Chlorosis',
      subtitle: 'pH Lockout • Yellow Young Leaves, Green Veins',
      summary: 'New center leaves turn bright yellow while leaf veins stay dark green.',
      definition:
          'Iron stays dissolved and drinkable only when water is slightly acidic (pH 5.5–6.4). Above pH 6.7, iron precipitates out and leaves turn yellow.',
      causeOrTargetTitle: 'Why It Happens',
      causeOrTargetBody: 'Water pH drifted too high (above 6.6) and locked out iron absorption.',
      actionSteps: [
        'Check your Tank Stats pH card first.',
        'Use pH Down gently in Controls to bring pH back into 5.8 – 6.2.',
      ],
      icon: Icons.science_outlined,
      accentColor: Color(0xFFFACC15),
    ),

    // Hydroponic Tips & Guidance
    AlmanacEntry(
      id: 'tip_ph_ec_order',
      category: AlmanacCategory.hydroponicTips,
      title: 'Golden Rule: Mix Nutrients Before Adjusting pH',
      subtitle: 'Beginner Water Setup Guide',
      summary: 'Always add Nutrient A & B first, wait 5 minutes for mixing, then adjust pH last.',
      definition:
          'Nutrient concentrates naturally shift water acidity. Adjusting pH before mixing nutrients wastes pH Down/Up and causes swinging readings.',
      causeOrTargetTitle: 'Step-by-Step Mixing Order',
      causeOrTargetBody: 'Water -> Nutrient A -> Stir/Wait -> Nutrient B -> Wait 5 min -> Check & Adjust pH.',
      actionSteps: [
        'Never pour Nutrient A and concentrated Nutrient B straight together in the same cup—mix into tank water separately so minerals do not clump.',
        'Wait for the 30–60 second pump mixing cycle before reading sensors again.',
      ],
      icon: Icons.tips_and_updates_outlined,
      accentColor: Color(0xFF0EA5E9),
    ),
    AlmanacEntry(
      id: 'tip_nft_slope',
      category: AlmanacCategory.hydroponicTips,
      title: 'NFT Shallow Film & Channel Slope',
      subtitle: 'Hardware Setup & Flow Guidance',
      summary: 'NFT roots need only a thin 2–3 mm film of water—never completely flooded pipes.',
      definition:
          'NFT stands for Nutrient Film Technique: a gentle 1–2% pipe slope lets a shallow stream bathe bottom roots while upper roots breathe oxygen in humid air.',
      causeOrTargetTitle: 'Healthy Flow Check',
      causeOrTargetBody: 'Flow rate: 1.0 – 1.5 L/min per channel  •  Slope: ~2 cm drop per 1 meter pipe.',
      actionSteps: [
        'Check return drain pipes daily so roots never clog the outlet and overflow.',
        'Keep submersible pump running continuously in NFT setups because channels hold very little standing water.',
      ],
      icon: Icons.waves_rounded,
      accentColor: Color(0xFF0EA5E9),
    ),
    AlmanacEntry(
      id: 'tip_cleaning',
      category: AlmanacCategory.hydroponicTips,
      title: 'Sanitizing Between Harvest Cycles',
      subtitle: 'Preventing Root & Leaf Disease',
      summary: 'Flushing pipes and scrubbing algae between batches prevents 90% of diseases.',
      definition:
          'Leftover dead root hairs and bio-film harbor bacteria and Pythium spores that immediately infect the next tray of seedlings if left uncleaned.',
      causeOrTargetTitle: 'Recommended Reset Routine',
      causeOrTargetBody: 'Do a full reservoir drain and wipe-down every 30 days or between harvests.',
      actionSteps: [
        'Flush channels with clean water and scrub net cups cleanly.',
        'Rinse pH and EC probes gently with clean water and recalibrate monthly.',
      ],
      icon: Icons.cleaning_services_outlined,
      accentColor: Color(0xFF10B981),
    ),
  ];

  static const List<IotComponentNode> iotComponents = [
    IotComponentNode(
      id: 'esp32',
      name: 'ESP32 Smart Controller Hub',
      shortLabel: 'ESP32 Hub',
      shape: IotComponentShape.esp32Controller,
      color: Color(0xFF22C55E),
      wiringOrTubingPath: 'Wi-Fi / MQTT ↔ FastAPI Backend & Mobile App',
      beginnerRole:
          'The brain of your hydroponic rack. Reads water sensors every few seconds and safely operates dosing pumps & LED timers.',
      maintenanceTip: 'Keep mounted dry above water level inside its vented splash-proof case.',
      pos3d: [-0.88, -0.05, 0.35],
      pathFromHub3d: [
        [-0.88, -0.05, 0.35],
      ],
    ),
    IotComponentNode(
      id: 'ph_probe',
      name: 'Analog pH Sensor Probe',
      shortLabel: 'pH Probe',
      shape: IotComponentShape.phProbe,
      color: Color(0xFFA855F7),
      wiringOrTubingPath: 'ESP32 GPIO 34 (ADC) → BNC Shielded Cable → Tank Reservoir',
      beginnerRole:
          'Measures water acidity (pH 0–14) so plant roots stay inside the 5.8–6.5 sweet spot where nutrients stay drinkable.',
      maintenanceTip: 'Never let the glass sensing bulb dry out; recalibrate monthly in pH 4.01 & 7.00 buffer.',
      pos3d: [-0.30, 0.62, 0.25],
      pathFromHub3d: [
        [-0.88, -0.05, 0.35],
        [-0.88, 0.42, 0.35],
        [-0.30, 0.42, 0.25],
        [-0.30, 0.62, 0.25],
      ],
    ),
    IotComponentNode(
      id: 'ec_probe',
      name: 'EC / TDS Conductivity Probe',
      shortLabel: 'EC Probe',
      shape: IotComponentShape.ecProbe,
      color: Color(0xFF0EA5E9),
      wiringOrTubingPath: 'ESP32 GPIO 35 (ADC) → Signal Board → Tank Reservoir',
      beginnerRole:
          'Measures how strong your plant food mix is (mS/cm) so you know when hungry leafy greens need extra nutrients.',
      maintenanceTip: 'Rinse electrodes gently with distilled water and keep away from air stone bubbles.',
      pos3d: [0.02, 0.62, 0.25],
      pathFromHub3d: [
        [-0.88, -0.05, 0.35],
        [-0.88, 0.36, 0.35],
        [0.02, 0.36, 0.25],
        [0.02, 0.62, 0.25],
      ],
    ),
    IotComponentNode(
      id: 'water_temp',
      name: 'Waterproof DS18B20 Temp Probe',
      shortLabel: 'Water Temp',
      shape: IotComponentShape.waterTempProbe,
      color: Color(0xFFF97316),
      wiringOrTubingPath: 'ESP32 GPIO 4 (1-Wire + 4.7kΩ Pull-up) → Tank Reservoir',
      beginnerRole:
          'Tracks reservoir water temperature (°C) to compensate EC readings and alert you before warm water invites root rot.',
      maintenanceTip: 'Ensure stainless probe tip stays submerged continuously in the main reservoir.',
      pos3d: [0.32, 0.62, 0.25],
      pathFromHub3d: [
        [-0.88, -0.05, 0.35],
        [-0.88, 0.30, 0.35],
        [0.32, 0.30, 0.25],
        [0.32, 0.62, 0.25],
      ],
    ),
    IotComponentNode(
      id: 'dosing_pumps',
      name: '4x Peristaltic Dosing Pumps',
      shortLabel: 'Dosing Pumps',
      shape: IotComponentShape.dosingPumpBank,
      color: Color(0xFFFACC15),
      wiringOrTubingPath: 'ESP32 PWM Relay Driver → Pump Heads → Silicone Feed Tubes to Tank',
      beginnerRole:
          'Delivers exact tiny drops (mL) of pH Up, pH Down, Nutrient A, and Nutrient B with built-in hourly & mixing safety locks.',
      maintenanceTip: 'Inspect silicone squeeze tubes every 3 months and verify check valves point into tank.',
      pos3d: [-0.88, 0.38, -0.25],
      pathFromHub3d: [
        [-0.88, -0.05, 0.35],
        [-0.88, 0.38, -0.25],
        [-0.45, 0.56, -0.15],
      ],
    ),
    IotComponentNode(
      id: 'water_pump',
      name: 'Submersible NFT Circulation Pump',
      shortLabel: 'Water Pump',
      shape: IotComponentShape.submersiblePump,
      color: Color(0xFF38BDF8),
      wiringOrTubingPath: 'Reservoir Bottom → 16mm Supply Hose → Top NFT Channels',
      beginnerRole:
          'Pushes nutrient water continuously up into the sloped plant channels so every root stays hydrated and oxygenated.',
      maintenanceTip: 'Clean intake sponge weekly so stray roots never block circulation.',
      pos3d: [0.46, 0.78, -0.10],
      pathFromHub3d: [
        [0.46, 0.78, -0.10],
        [0.68, 0.78, -0.10],
        [0.68, -0.18, -0.10],
        [0.45, -0.18, -0.10],
      ],
    ),
    IotComponentNode(
      id: 'led_bar',
      name: 'Full-Spectrum LED Grow Bar',
      shortLabel: 'LED Lights',
      shape: IotComponentShape.ledGrowBar,
      color: Color(0xFFFDE047),
      wiringOrTubingPath: 'ESP32 Smart Relay (GPIO 18) → 24V Driver → Overhead Canopy Bar',
      beginnerRole:
          'Replaces sunlight indoors on an automatic day/night timer (13–16 hrs/day) for fast, compact leafy growth.',
      maintenanceTip: 'Keep lights 20–30 cm above leaf tops so leaves do not bleach or overheat.',
      pos3d: [0.0, -0.78, 0.0],
      pathFromHub3d: [
        [-0.88, -0.05, 0.35],
        [-0.88, -0.78, 0.35],
        [0.0, -0.78, 0.0],
      ],
    ),
    IotComponentNode(
      id: 'level_sensor',
      name: 'Ultrasonic Reservoir Level Sensor',
      shortLabel: 'Water Level',
      shape: IotComponentShape.ultrasonicLevel,
      color: Color(0xFF4ADE80),
      wiringOrTubingPath: 'ESP32 Trig/Echo (GPIO 12/13) → Tank Lid Facing Water Surface',
      beginnerRole:
          'Measures how full your water tank is (%) and enforces the Low-Water Safety Cutoff so pumps never run dry.',
      maintenanceTip: 'Keep the twin ultrasonic cones dry and free of condensation droplets.',
      pos3d: [-0.05, 0.44, -0.22],
      pathFromHub3d: [
        [-0.88, -0.05, 0.35],
        [-0.88, 0.44, -0.22],
        [-0.05, 0.44, -0.22],
      ],
    ),
  ];
}
