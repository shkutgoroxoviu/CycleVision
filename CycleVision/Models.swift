import Foundation

// MARK: - Bike Model

struct Bike: Identifiable, Codable, Equatable {
    var id = UUID()
    var name: String
    var type: BikeType
    var brand: String
    var model: String
    var year: Int
    var color: String
    var wheelSize: String
    var frameSize: String
    var purchaseDate: Date
    var totalDistance: Double
    var notes: String
    
    static func == (lhs: Bike, rhs: Bike) -> Bool {
        lhs.id == rhs.id
    }
}

enum BikeType: String, Codable, CaseIterable {
    case road = "Road"
    case mountain = "Mountain"
    case hybrid = "Hybrid"
    case city = "City"
    case touring = "Touring"
    case bmx = "BMX"
    case folding = "Folding"
    case electric = "Electric"
    case gravel = "Gravel"
    case fixedGear = "Fixed Gear"
    
    var icon: String {
        switch self {
        case .road: return "figure.outdoor.cycle"
        case .mountain: return "mountain.2"
        case .hybrid: return "bicycle"
        case .city: return "building.2"
        case .touring: return "map"
        case .bmx: return "star"
        case .folding: return "arrow.down.right.and.arrow.up.left"
        case .electric: return "bolt"
        case .gravel: return "leaf"
        case .fixedGear: return "gear"
        }
    }
}

// MARK: - Maintenance Model

struct MaintenanceRecord: Identifiable, Codable {
    var id = UUID()
    var bikeId: UUID
    var type: MaintenanceType
    var date: Date
    var notes: String
    var cost: Double?
    var mileageAtService: Double?
}

enum MaintenanceType: String, Codable, CaseIterable {
    case chainLubrication = "Chain Lubrication"
    case tireInflation = "Tire Inflation"
    case brakeAdjustment = "Brake Adjustment"
    case gearTuning = "Gear Tuning"
    case wheelTruing = "Wheel Truing"
    case chainReplacement = "Chain Replacement"
    case tireReplacement = "Tire Replacement"
    case brakePadReplacement = "Brake Pad Replacement"
    case cableReplacement = "Cable Replacement"
    case fullService = "Full Service"
    case cleaning = "Cleaning"
    case inspection = "Inspection"
    case other = "Other"
    
    var icon: String {
        switch self {
        case .chainLubrication: return "drop"
        case .tireInflation: return "circle.circle"
        case .brakeAdjustment: return "hand.raised"
        case .gearTuning: return "gearshape.2"
        case .wheelTruing: return "circle.dashed"
        case .chainReplacement: return "link"
        case .tireReplacement: return "circle"
        case .brakePadReplacement: return "square.stack"
        case .cableReplacement: return "line.diagonal"
        case .fullService: return "wrench.and.screwdriver"
        case .cleaning: return "sparkles"
        case .inspection: return "magnifyingglass"
        case .other: return "ellipsis.circle"
        }
    }
    
    var recommendedInterval: Int {
        switch self {
        case .chainLubrication: return 200
        case .tireInflation: return 50
        case .brakeAdjustment: return 500
        case .gearTuning: return 500
        case .wheelTruing: return 1500
        case .chainReplacement: return 3000
        case .tireReplacement: return 4000
        case .brakePadReplacement: return 2000
        case .cableReplacement: return 3000
        case .fullService: return 1000
        case .cleaning: return 100
        case .inspection: return 300
        case .other: return 0
        }
    }
}

// MARK: - Checklist Model

struct Checklist: Identifiable, Codable {
    var id = UUID()
    var name: String
    var category: ChecklistCategory
    var items: [ChecklistItem]
    var createdDate: Date
}

struct ChecklistItem: Identifiable, Codable {
    var id = UUID()
    var title: String
    var isCompleted: Bool
}

enum ChecklistCategory: String, Codable, CaseIterable {
    case preRide = "Pre-Ride"
    case maintenance = "Maintenance"
    case touring = "Touring"
    case safety = "Safety"
    case seasonal = "Seasonal"
    case custom = "Custom"
    
    var icon: String {
        switch self {
        case .preRide: return "checkmark.circle"
        case .maintenance: return "wrench"
        case .touring: return "map"
        case .safety: return "shield"
        case .seasonal: return "leaf"
        case .custom: return "star"
        }
    }
    
    var defaultItems: [String] {
        switch self {
        case .preRide:
            return [
                "Check tire pressure",
                "Test front brake",
                "Test rear brake",
                "Check quick releases",
                "Inspect chain condition",
                "Test bell/horn",
                "Check lights (if applicable)",
                "Verify seat height"
            ]
        case .maintenance:
            return [
                "Clean frame and components",
                "Lubricate chain",
                "Check brake pads",
                "Inspect tire wear",
                "Tighten all bolts",
                "Check wheel true",
                "Inspect cables",
                "Clean drivetrain"
            ]
        case .touring:
            return [
                "Spare inner tube",
                "Tire levers",
                "Multi-tool",
                "Pump or CO2 inflator",
                "First aid kit",
                "Phone and charger",
                "Water bottles",
                "Snacks",
                "Rain jacket",
                "Route map/GPS"
            ]
        case .safety:
            return [
                "Helmet fits properly",
                "Front light charged",
                "Rear light charged",
                "Reflective gear ready",
                "Lock available",
                "ID and emergency contact",
                "Weather checked"
            ]
        case .seasonal:
            return [
                "Check for rust",
                "Replace worn tires",
                "Service brakes",
                "Full tune-up",
                "Clean and lube chain",
                "Check all cables",
                "Inspect frame for damage"
            ]
        case .custom:
            return []
        }
    }
}

// MARK: - Guide Content

struct GuideSection: Identifiable {
    let id = UUID()
    let title: String
    let icon: String
    let articles: [GuideArticle]
}

struct GuideArticle: Identifiable {
    let id = UUID()
    let title: String
    let content: String
    let tips: [String]
}

struct GuideContent {
    static let sections: [GuideSection] = [
        GuideSection(
            title: "Bike Types",
            icon: "bicycle",
            articles: [
                GuideArticle(
                    title: "Road Bikes",
                    content: "Road bikes are designed for speed and efficiency on paved surfaces. They feature lightweight frames, narrow tires (23-28mm), drop handlebars, and aggressive geometry that positions the rider in an aerodynamic posture. These bikes excel at covering long distances quickly and are popular for racing, fitness riding, and commuting on smooth roads.",
                    tips: [
                        "Best for: Long-distance riding, racing, fitness",
                        "Typical tire width: 23-32mm",
                        "Frame materials: Carbon fiber, aluminum, steel",
                        "Consider endurance geometry for comfort on longer rides"
                    ]
                ),
                GuideArticle(
                    title: "Mountain Bikes",
                    content: "Mountain bikes are built for off-road terrain with features like suspension systems, wide knobby tires, and durable frames. They come in several categories: hardtail (front suspension only), full suspension, cross-country, trail, enduro, and downhill. Each type is optimized for different riding conditions and trail difficulty.",
                    tips: [
                        "Hardtail: More efficient climbing, lower maintenance",
                        "Full suspension: Better control on rough terrain",
                        "Wheel sizes: 27.5\" or 29\" most common",
                        "Consider travel amount based on trail difficulty"
                    ]
                ),
                GuideArticle(
                    title: "City & Commuter Bikes",
                    content: "City bikes prioritize comfort and practicality for urban riding. They typically feature upright seating positions, fenders, chain guards, lights, and rack mounts. Internal hub gears and belt drives reduce maintenance needs. These bikes are designed for reliability in daily use rather than high performance.",
                    tips: [
                        "Look for integrated lights and fenders",
                        "Internal gear hubs need less maintenance",
                        "Step-through frames ease mounting/dismounting",
                        "Consider tire width for comfort on rough city streets"
                    ]
                ),
                GuideArticle(
                    title: "Hybrid Bikes",
                    content: "Hybrid bikes combine features from road and mountain bikes, creating versatile machines suitable for various surfaces. They offer a comfortable upright position, medium-width tires, and flat handlebars. Hybrids work well for commuting, light trail riding, and recreational cycling.",
                    tips: [
                        "Great all-around choice for beginners",
                        "Can handle light gravel and paved paths",
                        "Usually accommodate racks and fenders",
                        "Flat bars provide confident handling"
                    ]
                ),
                GuideArticle(
                    title: "Touring Bikes",
                    content: "Touring bikes are designed for long-distance travel with heavy loads. They feature sturdy frames, many mounting points for racks and bottles, relaxed geometry for comfort, and wider tire clearance. These bikes prioritize durability and stability over lightweight performance.",
                    tips: [
                        "Steel frames offer comfort and repairability",
                        "Look for multiple bottle cage mounts",
                        "Low gearing essential for loaded climbing",
                        "Consider hub dynamo for lighting"
                    ]
                )
            ]
        ),
        GuideSection(
            title: "Components",
            icon: "gearshape.2",
            articles: [
                GuideArticle(
                    title: "Drivetrain Basics",
                    content: "The drivetrain transfers pedaling power to the rear wheel. Key components include the crankset (chainrings and crank arms), chain, cassette (rear gears), and derailleurs (front and rear). Modern systems range from single chainring setups to complex multi-gear configurations with up to 24 speeds.",
                    tips: [
                        "Clean and lube chain every 100-200 miles",
                        "Replace chain before it stretches and damages gears",
                        "Match chain to drivetrain speed (9, 10, 11, 12-speed)",
                        "Shift under light pedaling pressure"
                    ]
                ),
                GuideArticle(
                    title: "Brake Systems",
                    content: "Modern bikes use either rim brakes or disc brakes. Rim brakes (caliper, cantilever, V-brake) squeeze the wheel rim to slow down. Disc brakes use a rotor attached to the hub with either cable-actuated (mechanical) or hydraulic calipers. Disc brakes offer more consistent performance in wet conditions.",
                    tips: [
                        "Disc brakes: Better wet weather performance",
                        "Hydraulic discs: More power with less hand effort",
                        "Rim brakes: Lighter and easier to maintain",
                        "Replace pads before metal backing contacts rotor/rim"
                    ]
                ),
                GuideArticle(
                    title: "Wheels & Tires",
                    content: "Wheels consist of the hub, spokes, rim, and tire. Common wheel sizes include 700c (road), 27.5\" and 29\" (mountain), and 26\" (older bikes and some specialty uses). Tire width and tread pattern significantly affect ride quality, grip, and rolling resistance.",
                    tips: [
                        "Wider tires can run lower pressure for comfort",
                        "Check tire pressure before each ride",
                        "Tubeless tires resist punctures better",
                        "Match tire width to intended use"
                    ]
                ),
                GuideArticle(
                    title: "Handlebars & Controls",
                    content: "Handlebar style affects riding position and control. Drop bars offer multiple hand positions and aerodynamics. Flat bars provide upright posture and direct steering. Riser bars lift the rider higher. Controls include brake levers, shifters (integrated or separate), and grips or bar tape.",
                    tips: [
                        "Bar width should roughly match shoulder width",
                        "Ergonomic grips reduce hand fatigue",
                        "Replace bar tape when worn or slippery",
                        "Adjust lever reach for comfortable braking"
                    ]
                ),
                GuideArticle(
                    title: "Frame & Fork",
                    content: "The frame is the bicycle's foundation, determining geometry, ride quality, and durability. Common materials include aluminum (light, affordable), carbon fiber (lightest, stiffest), steel (comfortable, durable), and titanium (premium balance). The fork connects the front wheel and affects steering and comfort.",
                    tips: [
                        "Aluminum: Best value for performance",
                        "Carbon: Lightest but more fragile to impacts",
                        "Steel: Classic feel, easy to repair",
                        "Check for cracks regularly, especially at welds"
                    ]
                )
            ]
        ),
        GuideSection(
            title: "Maintenance",
            icon: "wrench.and.screwdriver",
            articles: [
                GuideArticle(
                    title: "Basic Cleaning",
                    content: "Regular cleaning prevents premature wear and keeps your bike functioning smoothly. Use bike-specific cleaners or mild soap and water. Clean the frame, wheels, and drivetrain separately. Avoid high-pressure water which can force water into bearings. Dry thoroughly and apply fresh lubricant after washing.",
                    tips: [
                        "Clean drivetrain before the frame",
                        "Use a dedicated brush for the cassette",
                        "Degrease chain thoroughly before re-lubing",
                        "Wipe down after wet rides to prevent rust"
                    ]
                ),
                GuideArticle(
                    title: "Chain Care",
                    content: "The chain is your bike's hardest-working component. Clean it regularly with degreaser, then apply appropriate lubricant (wet lube for rainy conditions, dry lube for dusty conditions). Check chain wear with a chain checker tool - a stretched chain damages expensive cassettes and chainrings.",
                    tips: [
                        "Lube chain every 100-200 miles",
                        "Wipe excess lube to prevent dirt buildup",
                        "Replace chain at 0.5% stretch for best results",
                        "Never use WD-40 as chain lubricant"
                    ]
                ),
                GuideArticle(
                    title: "Brake Maintenance",
                    content: "Properly functioning brakes are essential for safety. For rim brakes, check pad wear and alignment regularly. For disc brakes, inspect pad thickness and rotor condition. Bleeding hydraulic brakes removes air bubbles that cause spongy feel. Cable-actuated brakes need occasional cable adjustment and replacement.",
                    tips: [
                        "Replace pads when wear indicator shows",
                        "Don't contaminate disc rotors with oil",
                        "Adjust cable tension as pads wear",
                        "Bed in new brake pads before hard use"
                    ]
                ),
                GuideArticle(
                    title: "Tire Maintenance",
                    content: "Proper tire pressure reduces flats and improves ride quality. Check pressure before each ride using a gauge - tires lose air gradually. Inspect tread for embedded debris, cuts, and wear indicators. Rotate tires if rear wears faster. Replace tires when tread is worn or sidewalls show damage.",
                    tips: [
                        "Check pressure when tires are cold",
                        "Lower pressure for comfort, raise for efficiency",
                        "Remove embedded glass/debris promptly",
                        "Store bikes with tires off ground if possible"
                    ]
                ),
                GuideArticle(
                    title: "Seasonal Service",
                    content: "Perform comprehensive maintenance at season start and end. This includes checking all bolts, inspecting frame for damage, servicing headset and bottom bracket, replacing worn cables and housing, and deep cleaning. Winter storage should include full cleaning, light lubrication, and proper tire inflation.",
                    tips: [
                        "Use torque wrench for carbon components",
                        "Replace cables and housing annually",
                        "Check wheel bearings for play",
                        "Service suspension per manufacturer schedule"
                    ]
                )
            ]
        ),
        GuideSection(
            title: "Safety",
            icon: "shield.checkered",
            articles: [
                GuideArticle(
                    title: "Helmet Basics",
                    content: "A properly fitted helmet is your most important safety equipment. It should sit level on your head, covering your forehead without tilting back. The straps should form a V under each ear, and the chin strap should be snug enough that only one finger fits between strap and chin. Replace helmets after any crash.",
                    tips: [
                        "Replace helmet every 3-5 years",
                        "Always replace after a crash impact",
                        "Look for CPSC certification",
                        "Adjust fit system for secure, comfortable fit"
                    ]
                ),
                GuideArticle(
                    title: "Visibility & Lights",
                    content: "Being seen is crucial for cycling safety. Use front (white) and rear (red) lights in low-light conditions - many areas require them by law. Reflective clothing, ankle bands, and wheel reflectors increase visibility. Bright colored clothing helps during daylight. Position lights where they won't be blocked by bags.",
                    tips: [
                        "Flash mode catches attention better",
                        "Use lights even in daylight for visibility",
                        "Check battery before each ride",
                        "Reflective tape on frame adds passive visibility"
                    ]
                ),
                GuideArticle(
                    title: "Road Rules",
                    content: "Cyclists generally must follow the same rules as motorists. Ride with traffic, not against it. Use hand signals for turns and stops. Obey traffic signs and signals. Yield to pedestrians. Stay in designated bike lanes where available. Be predictable - maintain straight lines and avoid sudden movements.",
                    tips: [
                        "Signal intentions clearly and early",
                        "Make eye contact with drivers at intersections",
                        "Take the lane when necessary for safety",
                        "Stay alert at intersections - most common crash location"
                    ]
                ),
                GuideArticle(
                    title: "Bike Lane Safety",
                    content: "Bike lanes provide designated space but require awareness. Watch for cars turning across the lane, especially at driveways and intersections. Be cautious of the door zone near parked cars. Use protected bike lanes where available. On shared paths, announce when passing pedestrians and slow down in crowded areas.",
                    tips: [
                        "Stay 3-4 feet from parked cars to avoid doors",
                        "Watch for vehicles turning right",
                        "Slow down at intersections and driveways",
                        "Use bell or voice to alert pedestrians"
                    ]
                ),
                GuideArticle(
                    title: "Emergency Preparedness",
                    content: "Be prepared for common ride problems. Carry basic tools including tire levers, spare tube, pump or CO2, and multi-tool. Know how to fix a flat tire. Carry ID and emergency contact information. Have a charged phone for emergencies. Tell someone your planned route for longer rides.",
                    tips: [
                        "Practice flat repair at home first",
                        "Carry emergency contact card in jersey",
                        "Know basic roadside repairs",
                        "Store emergency cash under handlebar tape"
                    ]
                )
            ]
        ),
        GuideSection(
            title: "Accessories",
            icon: "bag",
            articles: [
                GuideArticle(
                    title: "Essential Gear",
                    content: "Beyond the bike itself, certain accessories enhance safety and enjoyment. A quality helmet is mandatory. Lights are essential for visibility. A lock protects your investment. A floor pump with gauge makes tire maintenance easy. A basic multi-tool handles trailside adjustments.",
                    tips: [
                        "Invest in a good quality U-lock or chain",
                        "Floor pumps are easier than portable pumps",
                        "Keep a repair kit on every ride",
                        "Quality gear often lasts longer"
                    ]
                ),
                GuideArticle(
                    title: "Comfort Accessories",
                    content: "Comfort items make riding more enjoyable. Padded shorts reduce saddle discomfort. Gloves protect hands and improve grip. Cycling-specific eyewear shields from sun, wind, and debris. A properly fitted saddle prevents numbness and pain. Consider saddle angle and position adjustments before buying a new saddle.",
                    tips: [
                        "Try multiple saddles before committing",
                        "Padded shorts work better than padded saddles",
                        "Clear lens glasses useful for low-light riding",
                        "Gloves reduce vibration fatigue"
                    ]
                ),
                GuideArticle(
                    title: "Carrying Solutions",
                    content: "Different riding needs different cargo solutions. Rack-mounted panniers offer the most capacity for commuting and touring. Frame bags and seat bags work for lighter loads. Handlebar bags provide quick access to snacks and phone. Backpacks work but put weight on your body rather than the bike.",
                    tips: [
                        "Low, bike-mounted weight is most stable",
                        "Waterproof bags essential for commuting",
                        "Balance weight evenly on both sides",
                        "Consider quick-release systems for convenience"
                    ]
                ),
                GuideArticle(
                    title: "Technology & Computers",
                    content: "Cycling computers and apps track rides, navigate routes, and monitor performance. Basic units show speed, distance, and time. Advanced GPS computers provide navigation, training metrics, and smartphone integration. Many cyclists use smartphone apps for casual tracking - mount securely and consider battery usage.",
                    tips: [
                        "GPS units work without cell service",
                        "Secure phone mounts protect expensive devices",
                        "Heart rate and cadence sensors add training data",
                        "Sync data to training platforms for analysis"
                    ]
                ),
                GuideArticle(
                    title: "Weather Protection",
                    content: "Be prepared for weather changes on rides. A packable rain jacket protects against unexpected showers. Fenders keep spray off you and the bike. Arm and leg warmers allow temperature adjustment. In cold weather, layering works better than bulky single layers. Cover extremities - hands, feet, ears - first.",
                    tips: [
                        "Pack jacket if rain is possible",
                        "Waterproof shoe covers keep feet dry",
                        "Wind protection more important than insulation",
                        "Fenders make wet commutes bearable"
                    ]
                )
            ]
        )
    ]
}

