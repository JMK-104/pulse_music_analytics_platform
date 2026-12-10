import random
import numpy as np
from datetime import date, datetime, timedelta

import config
from utils import (
    generate_uuid,
    random_choice,
    random_date,
    weighted_choice,
)


# =============================================================================
# NAME DATA
# =============================================================================

FIRST_NAMES = {
    # North America
    "north_america": {
        "usa": {
            "male": ["James", "John", "Michael", "David", "Daniel", "Robert", "William", "Joseph", "Thomas", "Christopher",
            "Matthew", "Andrew", "Anthony", "Joshua", "Benjamin", "Samuel", "Liam", "Noah", "Ethan", "Lucas", "Mason",
            "Logan", "Oliver", "Elijah", "Henry", "Sebastian"],
            "female": ["Emily", "Emma", "Olivia", "Sophia", "Isabella", "Mia", "Charlotte", "Amelia", "Harper", "Evelyn",
            "Grace", "Ella", "Ava"]
        },
        "can": {
            "male": ["James", "John", "Michael", "David", "Daniel", "Robert", "William", "Joseph", "Thomas", "Christopher",
            "Matthew", "Andrew", "Anthony", "Joshua", "Benjamin", "Samuel", "Liam", "Noah", "Oliver", "Lucas", "Theodore",
            "Jack", "Leo", "Émile", "Gabriel", "Louis", "Raphaël", "Félix", "Arthur", "Olivier", "Jacob", "Ethan", "Nathan",
            "Aiden", "Aarav", "Arjun", "Muhammad", "Haruto", "Wei", "Kai"],
            "female": ["Emily", "Emma", "Olivia", "Sophia", "Isabella", "Mia", "Charlotte", "Amelia", "Harper", "Evelyn",
            "Grace", "Ella", "Ava", "Chloe", "Léa", "Florence", "Alice", "Juliette", "Camille", "Zoe", "Riya", "Priya",
            "Aisha", "Yuna", "Mei", "Amara", "Zara"]
        }
    },

    # Europe
    "europe": {
        "europe_esp": {
            "male": ["Mateo", "Alejandro", "Pablo", "Diego", "Javier", "Gabriel", "Hugo", "Manuel"],
            "female": ["Lucia", "Sofia", "Carmen", "Valentina", "Isabella", "Camila", "Ines", "Alba", "Beatriz", "Mariana"]
        },
        "europe_fr": {
            "male": ["Pierre", "Jean", "Luc", "Antoine", "Louis", "Gabriel", "Hugo", "Nathan"],
            "female": ["Chloe", "Marie", "Sophie", "Camille", "Juliette", "Manon", "Lea", "Emma", "Amelie", "Charlotte"]
        },
        "europe_de": {
            "male": ["Hans", "Stefan", "Lukas", "Felix", "Leon", "Paul", "Jonas", "Maximilian", "Matthias"],
            "female": ["Greta", "Hannah", "Anna", "Lena", "Emilia", "Johanna", "Clara"]
        },
        "europe_it": {
            "male": ["Marco", "Luca", "Leonardo", "Alessandro", "Matteo", "Giovanni", "Lorenzo", "Gabriele", "Riccardo"],
            "female": ["Giulia", "Francesca", "Sofia", "Chiara", "Aurora", "Elena", "Beatrice"]
        },
        "europe_nor": {
            "male": ["Elias", "Oscar", "Emil", "Magnus", "Erik", "Olav", "William", "Isak"],
            "female": ["Alice", "Nora", "Astrid", "Ingrid", "Sigrid", "Freja", "Linnea", "Maja"]
        },
        "europe_ned": {
            "male": ["Daan", "Sem", "Bram", "Milan", "Thijs", "Luuk", "Mees", "Finn", "Niels"],
            "female": ["Sophie", "Emma", "Julia", "Lotte", "Tess", "Noor", "Eva"]
        }
    },

    # British Isles
    "british_isles": {
        "uk": {
            "male": ["Oliver", "George", "Harry", "Arthur", "Jack", "Charlie", "Oscar", "Alfie", "Freddie", "Theodore",
            "William", "Edward", "Archie", "Henry", "James", "Thomas", "John", "David", "Joseph", "Daniel", "Alexander",
            "Samuel", "Benjamin", "Matthew", "Joshua", "Charles", "Alistair"],
            "female": ["Olivia", "Amelia", "Isla", "Ava", "Lily", "Isabella", "Freya", "Poppy", "Florence", "Elsie",
            "Charlotte", "Grace", "Emily", "Sophie", "Alice", "Daisy", "Mary", "Elizabeth", "Margaret", "Sarah", "Victoria",
            "Eleanor", "Lucy", "Hannah", "Rose", "Catherine", "Jessica", "Rebecca", "Beatrice", "Imogen", "Felicity"]
        },
        "ireland": {
            "male": ["Jack", "James", "Noah", "Daniel", "Conor", "Liam", "Finn", "Sean", "Cian", "Oisin", "Fionn", "Tadhg",
            "Oliver", "Patrick", "John", "Michael", "Joseph", "Thomas", "Eoin", "Aidan", "Darragh", "Rian", "Cathal",
            "Declan", "Fergus", "Padraig", "Ronan", "Cillian", "Shane", "Colm"],
            "female": ["Aoife", "Saoirse", "Emily", "Grace", "Fiadh", "Ella", "Cara", "Niamh", "Clodagh", "Roisin", "Ciara",
            "Orla", "Erin", "Molly", "Hannah", "Eabha", "Ava", "Lucy", "Mary", "Bridget", "Catherine", "Margaret", "Eimear",
            "Siobhan", "Deirdre", "Grainne", "Aisling", "Maeve", "Fiona", "Orlaith", "Sinead", "Mairead", "Eilis"]
        }
    },

    # Australia & New Zealand
    "aus_nz": {
        "aus": {
            "male": ["Oliver", "Noah", "Jack", "William", "Henry", "Leo", "Charlie", "Thomas", "Lucas", "James", "Theodore",
            "Hudson", "Liam", "Mason", "Ethan"],
            "female": ["Olivia", "Charlotte", "Amelia", "Isla", "Mia", "Ava", "Grace", "Matilda", "Harper", "Ella", "Willow",
            "Ruby", "Sophie", "Chloe", "Evie", "Lily", "Ivy"]
        },
        "nz": {
            "male": ["Oliver", "Noah", "Leo", "Luca", "Jack", "Lucas", "Theodore", "George", "Charlie", "William", "Arlo",
            "Wiremu", "Tane", "Nikau"],
            "female": ["Isla", "Amelia", "Charlotte", "Ava", "Mila", "Isabella", "Harper", "Lily", "Ella", "Sophie", "Willow",
            "Mia", "Ruby", "Maia", "Aria", "Anahera", "Aroha"]
        }
    },

    # Latin America
    "latin_america": {
        "latin_america_mex": {
            "male": ["Mateo", "Santiago", "Sebastian", "Leonardo", "Matias", "Diego", "Alejandro", "Emiliano", "Daniel",
            "Gabriel", "Rodrigo"],
            "female": ["Valentina", "Sofia", "Camila", "Valeria", "Isabella", "Ximena", "Mariana", "Regina", "Fernanda",
            "Renata", "Lucia", "Andrea"]
        },
        "latin_america_bra": {
            "male": ["Mateus", "Gabriel", "Lucas", "Pedro", "Rafael", "Joao", "Miguel", "Davi", "Heitor", "Arthur", "Bernardo",
            "Theo", "Lorenzo"],
            "female": ["Beatriz", "Helena", "Alice", "Laura", "Manuela", "Julia", "Valentina", "Isadora", "Luiza", "Mariana",
            "Leticia"]
        },
        "latin_america_arg": {
            "male": ["Mateo", "Benjamin", "Joaquin", "Thiago", "Lautaro", "Felipe", "Tomas", "Santino", "Bautista", "Franco",
            "Agustin"],
            "female": ["Valentina", "Martina", "Catalina", "Lucia", "Sofia", "Emilia", "Mora", "Jazmin", "Alma", "Julieta",
            "Milagros", "Camila", "Abril"]
        },
        "latin_america_col": {
            "male": ["Santiago", "Sebastian", "Samuel", "Nicolas", "Alejandro", "Daniel", "Juan", "Andres", "David", "Felipe",
            "Martin", "Emmanuel"],
            "female": ["Valentina", "Isabella", "Mariana", "Luciana", "Gabriela", "Sara", "Salome", "Manuela", "Antonella",
            "Juliana", "Maria", "Daniela"]
        },
        "latin_america_per": {
            "male": ["Mateo", "Santiago", "Sebastian", "Diego", "Gabriel", "Joaquin", "Thiago", "Adrian", "Alessandro",
            "Nicolas", "Luis", "Alonso"],
            "female": ["Camila", "Valentina", "Luciana", "Maria", "Lucia", "Daniela", "Mia", "Zoe", "Ximena", "Ariana",
            "Mariana", "Claudia"]
        },
        "latin_america_chi": {
            "male": ["Mateo", "Agustin", "Benjamin", "Vicente", "Tomas", "Joaquin", "Maximiliano", "Gaspar", "Martin",
            "Alonso", "Lucas", "Facundo"],
            "female": ["Sofia", "Isidora", "Emilia", "Florencia", "Josefa", "Antonia", "Maite", "Amanda", "Trinidad",
            "Catalina", "Fernanda", "Paz"]
        }
    },

    # Africa
    "africa": {
        "africa_south": {
            "male": ["Thabo", "Sipho", "Mandla", "Bongani", "Sibusiso", "Themba", "John", "Steven", "Michael", "David",
            "Peter"],
            "female": ["Lerato", "Naledi", "Nomsa", "Lindiwe", "Ayanda", "Zanele", "Mary", "Sarah", "Grace", "Nomvula",
            "Thandiwe", "Buhle", "Nkosazana"]
        },
        "africa_nigeria": {
            "male": ["Chidi", "Emeka", "Adebayo", "Oluwaseun", "Tunde", "Oluwaseyi", "Nnamdi", "John", "Michael", "Samuel",
            "Muhammed", "Faruq", "Ibrahim"],
            "female": ["Ngozi", "Chinwe", "Ifeoma", "Adaeze", "Amaka", "Mary", "Grace", "Esther", "Aisha", "Fatima", "Zainab"]
        },
        "africa_kenya": {
            "male": ["Kiprop", "Baraka", "Kamau", "Otieno", "Kipchoge", "Jabari", "John", "Peter", "Daniel", "Brian"],
            "female": ["Wanjiru", "Akinyi", "Njeri", "Wambui", "Achieng", "Zuri", "Mary", "Grace", "Faith", "Mercy", "Mwende",
            "Nekesa", "Chebet", "Atieno"]
        },
        "africa_uganda": {
            "male": ["Kato", "Wasswa", "Mugisha", "Ssemanda", "Mukasa", "Okello", "John", "Peter", "Joseph", "Daniel"],
            "female": ["Nakato", "Namakula", "Nankya", "Nabirye", "Achen", "Atim", "Mary", "Grace", "Sarah", "Esther", "Akello",
            "Apio", "Kiconco", "Asiimwe"]
        },
        "africa_ghana": {
            "male": ["Kwame", "Kofi", "Yaw", "Kojo", "Kweku", "John", "Joseph", "Daniel", "Michael", "Kwadwo"],
            "female": ["Ama", "Abena", "Akosua", "Adwoa", "Efua", "Afia", "Mary", "Grace", "Esther", "Elizabeth", "Akua", "Esi",
            "Yaa"]
        }
    },

    # South Asia
    "south_asia": {
        "south_asia_india": {
            "male": ["Aarav", "Vihaan", "Rohan", "Ishaan", "Arjun", "Aditya", "Rahul", "Vikram"],
            "female": ["Ananya", "Priya", "Aditi", "Diya", "Kavya", "Meera", "Neha", "Saanvi"]
        },
        "south_asia_pakistan": {
            "male": ["Muhammad", "Ahmed", "Ali", "Hassan", "Usman", "Bilal"],
            "female": ["Ayesha", "Fatima", "Zainab", "Maryam", "Hira", "Sana"]
        },
        "south_asia_bangladesh": {
            "male": ["Rahim", "Karim", "Tanvir", "Imran", "Farhan", "Rafi"],
            "female": ["Nusrat", "Ayesha", "Sadia", "Sumaiya", "Nabila", "Tasnim"]
        },
        "south_asia_sri_lanka": {
            "male": ["Kasun", "Nimal", "Chaminda", "Dilan", "Kavindu"],
            "female": ["Anjali", "Dilini", "Sanduni", "Tharushi", "Amaya"]
        }
    },

    # East Asia
    "east_asia": {
        "east_asia_japan": {
            "male": ["Kenji", "Hiroshi", "Ren", "Haruto", "Sota", "Akira", "Takumi", "Daiki", "Riku", "Kaito", "Shota", "Yuto"],
            "female": ["Yuki", "Sakura", "Hana", "Yui", "Aoi", "Mei", "Hinata", "Rin", "Mio", "Hina", "Nanami", "Emi"]
        },
        "east_asia_china": {
            "male": ["Wei", "Jun", "Ming", "Lei", "Hao", "Chen", "Yuchen", "Zihan", "Yuxuan", "Haoran", "Qiang", "Rui"],
            "female": ["Fang", "Xia", "Ying", "Jing", "Yan", "Xinyi", "Lihua", "Meilin", "Xiaoyu", "Jia", "Yutong"]
        },
        "east_asia_korea": {
            "male": ["Min-jun", "Seo-jun", "Ji-ho", "Ha-jun", "Do-yun", "Ye-jun", "Eun-woo", "Si-woo", "Jun-ho", "Hyun-woo",
            "Seung-min"],
            "female": ["Seo-yeon", "Ji-woo", "Min-seo", "Ha-eun", "Su-bin", "Ji-min", "Ji-yu", "Da-eun", "Ye-eun", "Soo-ah",
            "Yu-jin", "Hye-jin", "Min-ji"]
        }
    }
}

LAST_NAMES = {
    # North America
    "north_america": {
        "usa": ["Smith", "Johnson", "Williams", "Brown", "Jones", "Garcia", "Miller", "Davis", "Wilson", "Anderson", "Thomas",
        "Taylor", "Moore", "Jackson", "Martin", "Lee", "Harris", "Clark", "Lewis", "Walker", "Hall", "Allen", "Young", "King",
        "Wright", "Scott", "Green", "Baker", "Adams", "Nelson", "Carter", "Mitchell", "Roberts", "Turner", "Phillips",
        "Campbell", "Parker", "Evans", "Edwards"],
        "can": ["Smith", "Johnson", "Williams", "Brown", "Jones", "Garcia", "Miller", "Davis", "Wilson", "Anderson", "Thomas",
        "Taylor", "Moore", "Jackson", "Martin", "Lee", "Harris", "Clark", "Lewis", "Walker", "Hall", "Allen", "Young", "King",
        "Wright", "Scott", "Green", "Baker", "Adams", "Nelson", "Carter", "Mitchell", "Roberts", "Turner", "Phillips",
        "Campbell", "Parker", "Evans", "Edwards", "Smith", "Brown", "Tremblay", "Martin", "Roy", "Wilson", "MacDonald", 
        "Gagnon", "Johnson", "Taylor", "Cote", "Campbell", "Anderson", "Jones", "Leblanc", "Bouchard", "Lee", "Miller", "Gauthier", 
        "White", "Fortin", "Lavoie", "Pelletier", "Bergeron", "Caron", "McLeod", "Sutherland", "Wolfe", "Rossi", "Silva", "Novak", 
        "Ivanov", "Dubois", "Moreau", "Laurent", "Simon", "Michel", "Lefebvre", "Leroy", "Roux", "Bertrand", "Morel", "Fournier", 
        "Girard", "Fontaine", "Lambert", "Dupont", "Mercier"]
    },   
    
    # Europe
    "europe": {
        "europe_esp": ["Garcia", "Rodriguez", "Martinez", "Lopez", "Hernandez", "Gonzalez", "Perez", "Sanchez", "Romero",
        "Torres", "Diaz", "Alvarez", "Silva", "Santos", "Oliveira", "Costa", "Sousa", "Pereira"],
        "europe_fr": ["Dubois", "Moreau", "Laurent", "Simon", "Michel", "Lefebvre", "Leroy", "Roux", "Bertrand", "Morel",
        "Fournier", "Girard", "Fontaine", "Lambert", "Dupont", "Mercier"],
        "europe_de": ["Schmidt", "Weber", "Wagner", "Becker", "Fischer", "Meyer", "Schulz", "Hoffmann", "Schneider", "Bauer",
        "Richter", "Koch", "Wolf", "Schroder", "Neumann", "Zimmermann"],
        "europe_it": ["Rossi", "Russo", "Ferrari", "Esposito", "Bianchi", "Romano", "Colombo", "Ricci", "Marino", "Greco",
        "Bruno", "Gallo", "Conti", "De Luca", "Mancini", "Costa"],
        "europe_nor": ["Andersson", "Johansson", "Karlsson", "Nilsson", "Eriksson", "Larsson", "Olsson", "Hansen", "Johansen",
        "Olsen", "Larsen", "Berg", "Haugen", "Nilsen", "Dahl", "Lund"],
        "europe_ned": ["De Jong", "Jansen", "De Vries", "Van den Berg", "Van Dijk", "Bakker", "Janssen", "Visser", "Smit",
        "Meijer", "De Boer", "Mulder", "De Groot", "Bos", "Vos", "Peters"]
        },
    
    # British Isles
    "british_isles": {
        "uk": ["Smith", "Jones", "Taylor", "Brown", "Williams", "Wilson", "Johnson", "Davies", "Robinson", "Wright", "Thompson",
        "Evans", "Walker", "White", "Roberts", "Green", "Hall", "Wood", "Jackson", "Clarke", "Harris", "Lewis", "Martin", "Lee",
        "Thomson", "Campbell", "Stewart", "MacDonald", "Reid", "Morgan", "Griffiths", "Hughes"],
        "ireland": ["Murphy", "Kelly", "Byrne", "Ryan", "O'Brien", "Walsh", "O'Sullivan", "O'Connor", "Doyle", "McCarthy",
        "Gallagher", "Doherty", "Kennedy", "Lynch", "Murray", "Quinn", "Moore", "McLoughlin", "Carroll", "Connolly", "Brennan",
        "Dunne", "Burke", "Fitzgerald", "Flanagan", "Kavanagh", "Nolan", "Sheehan", "Healy", "Foley", "O'Neill", "Power"]
    },

    # Australia & New Zealand
    "aus_nz": {
        "aus": ["Smith", "Jones", "Williams", "Brown", "Wilson", "Taylor", "Johnson", "White", "Martin", "Anderson", "Thompson",
        "Nguyen", "Thomas", "Walker", "Harris", "Lee", "Ryan", "Robinson", "Kelly", "King", "Campbell", "Mitchell", "Roberts",
        "Chen", "Singh", "Patel", "Wang", "Li", "Clarke", "Wright", "Scott", "Young"],
        "nz": ["Smith", "Williams", "Brown", "Taylor", "Wilson", "Jones", "Anderson", "Thomas", "Thompson", "Harris", "Martin",
        "Clark", "Robinson", "Walker", "Wright", "King", "Lewis", "Lee", "White", "Hall", "McKenzie", "Campbell", "Fraser",
        "MacDonald", "Reid", "Rangi", "Wihongi", "Ngata", "Kingi", "Tawhai", "Patel", "Singh"]
    },
    
    # Latin America
    "latin_america": {
        "latin_america_mex": ["Hernandez", "Garcia", "Martinez", "Lopez", "Gonzalez", "Rodriguez", "Perez", "Sanchez", "Ramirez",
        "Torres", "Flores", "Rivera", "Gomez", "Diaz", "Cruz", "Morales"],
        "latin_america_bra": ["Silva", "Santos", "Oliveira", "Souza", "Pereira", "Costa", "Rodrigues", "Almeida", "Nascimento",
        "Lima", "Araujo", "Fernandes", "Carvalho", "Gomes", "Martins", "Ribeiro"],
        "latin_america_arg": ["Gonzalez", "Rodriguez", "Gomez", "Fernandez", "Lopez", "Diaz", "Martinez", "Perez", "Sanchez",
        "Romero", "Alvarez", "Torres", "Ruiz", "Acosta", "Medina", "Herrera"],
        "latin_america_col": ["Rodriguez", "Martinez", "Garcia", "Gomez", "Lopez", "Gonzalez", "Hernandez", "Sanchez", "Ramirez",
        "Diaz", "Torres", "Vargas", "Castro", "Rojas", "Moreno", "Jimenez"],
        "latin_america_per": ["Quispe", "Flores", "Sanchez", "Garcia", "Rodriguez", "Rojas", "Huaman", "Mamani", "Vargas",
        "Lopez", "Ramos", "Chavez", "Diaz", "Torres", "Castillo", "Gutierrez"],
        "latin_america_chi": ["Gonzalez", "Munoz", "Rojas", "Diaz", "Perez", "Soto", "Contreras", "Silva", "Martinez", "Sepulveda",
        "Morales", "Rodriguez", "Lopez", "Fuentes", "Hernandez", "Torres"]
    },
    
    # Africa
    "africa": {
        "africa_south": ["Dlamini", "Nkosi", "Khumalo", "Ndlovu", "Mokoena", "Molefe", "Zulu", "Naidoo", "Botha", "Van der Merwe",
        "Mahlangu", "Mthembu"],
        "africa_nigeria": ["Okafor", "Adeleke", "Okonkwo", "Adeyemi", "Balogun", "Eze", "Nwosu", "Obi", "Ibrahim", "Musa",
        "Afolabi", "Olawale"],
        "africa_kenya": ["Omondi", "Kamau", "Mwangi", "Otieno", "Kipchoge", "Kiptoo", "Wanjala", "Njoroge", "Kimani", "Ochieng",
        "Kariuki", "Mutua"],
        "africa_uganda": ["Mukasa", "Kigozi", "Namubiru", "Ssemanda", "Nabirye", "Okello", "Otim", "Mugisha", "Tumusiime",
        "Kato", "Wasswa", "Nankya"],
        "africa_ghana": ["Mensah", "Owusu", "Appiah", "Asante", "Boateng", "Osei", "Adjei", "Agyeman", "Acheampong", "Darko",
        "Addo", "Quaye"]
    },

    # South Asia
    "south_asia": {
        "south_asia_india": ["Patel", "Kumar", "Sharma", "Gupta", "Joshi", "Verma", "Singh", "Shah", "Mehta", "Reddy", "Rao",
        "Nair", "Iyer", "Desai", "Kapoor", "Malhotra"],
        "south_asia_pakistan": ["Khan", "Ahmed", "Ali", "Hussain", "Sheikh", "Malik", "Qureshi", "Butt", "Chaudhry", "Iqbal",
        "Raza", "Siddiqui"],
        "south_asia_bangladesh": ["Rahman", "Islam", "Ahmed", "Hossain", "Chowdhury", "Khan", "Hasan", "Karim", "Haque",
        "Uddin", "Akter", "Begum"],
        "south_asia_sri_lanka": ["Perera", "Fernando", "Silva", "Jayasinghe", "Bandara", "Gunawardena", "Senanayake", "Dissanayake",
        "Wickramasinghe", "Rathnayake"]
    },
    # East Asia
    "east_asia": {
        "east_asia_japan": ["Sato", "Suzuki", "Takahashi", "Tanaka", "Watanabe", "Ito", "Yamamoto", "Nakamura", "Kobayashi",
        "Kato", "Yoshida", "Yamada", "Sasaki", "Yamaguchi", "Matsumoto", "Inoue", "Kimura", "Shimizu", "Hayashi", "Saito",
        "Yamazaki", "Mori", "Abe", "Ikeda"],
        "east_asia_china": ["Wang", "Li", "Zhang", "Liu", "Chen", "Yang", "Huang", "Zhao", "Wu", "Zhou", "Xu", "Sun", "Ma",
        "Zhu", "Hu", "Guo", "He", "Gao", "Lin", "Luo", "Zheng", "Liang", "Xie", "Song"],
        "east_asia_korea": ["Kim", "Lee", "Park", "Choi", "Jung", "Kang", "Cho", "Yoon", "Jang", "Lim", "Han", "Shin", "Seo",
        "Kwon", "Hwang", "Ahn", "Song", "Jeon", "Hong", "Oh", "Moon", "Ryu", "Bae", "Baek"]
    }
}

# =============================================================================
# CITY DATA
# =============================================================================

LOCATIONS = {
    # North America
    "north_america": {
        "usa": {
            "United States": ["New York", "Los Angeles", "Chicago", "Houston", "Seattle"]
        },
        "can": {
            "Canada": ["Toronto", "Vancouver", "Montreal", "Calgary", "Ottawa"]
        }
    },

    # Europe
    "europe": {
        "europe_esp": {
            "Spain": ["Madrid", "Barcelona", "Valencia", "Seville", "Bilbao"],
            "Portugal": ["Lisbon", "Porto", "Braga", "Coimbra", "Faro"]
        },
        "europe_fr": {
            "France": ["Paris", "Marseille", "Lyon", "Toulouse", "Nice"],
            "Belgium": ["Brussels", "Antwerp", "Ghent", "Bruges", "Liege"],
            "Switzerland": ["Zurich", "Geneva", "Basel", "Bern", "Lausanne"]
        },
        "europe_de": {
            "Germany": ["Berlin", "Hamburg", "Munich", "Cologne", "Frankfurt"],
            "Austria": ["Vienna", "Graz", "Linz", "Salzburg", "Innsbruck"]
        },
        "europe_it": {
            "Italy": ["Rome", "Milan", "Naples", "Turin", "Florence"]
        },
        "europe_nor": {
            "Sweden": ["Stockholm", "Gothenburg", "Malmo", "Uppsala", "Vasteras"],
            "Norway": ["Oslo", "Bergen", "Trondheim", "Stavanger", "Tromso"]
        },
        "europe_ned": {
            "Netherlands": ["Amsterdam", "Rotterdam", "The Hague", "Utrecht", "Eindhoven"]
        }
    },

    # British Isles
    "british_isles": {
        "uk": {
            "England": ["London", "Manchester", "Birmingham", "Liverpool", "Leeds"],
            "Scotland": ["Edinburgh", "Glasgow", "Aberdeen", "Dundee", "Inverness"],
            "Wales": ["Cardiff", "Swansea", "Newport", "Bangor", "Wrexham"],
            "Northern Ireland": ["Belfast", "Derry", "Lisburn", "Newry", "Armagh"]
        },
        "ireland": {
            "Republic of Ireland": ["Dublin", "Cork", "Galway", "Limerick", "Waterford"]
        }
    },

    # Australia and New Zealand
    "aus_nz": {
        "aus": {
            "Australia": ["Sydney", "Melbourne", "Brisbane", "Perth", "Adelaide"]
        },
        "nz": {
            "New Zealand": ["Auckland", "Wellington", "Christchurch", "Hamilton", "Dunedin"]
        }
    },

    # Latin America
    "latin_america": {
        "latin_america_mex": {
            "Mexico": ["Mexico City", "Guadalajara", "Monterrey", "Puebla", "Merida"]
        },
        "latin_america_bra": {
            "Brazil": ["Sao Paulo", "Rio de Janeiro", "Brasilia", "Salvador", "Curitiba"]
        },
        "latin_america_arg": {
            "Argentina": ["Buenos Aires", "Cordoba", "Rosario", "Mendoza", "La Plata"]
        },
        "latin_america_col": {
            "Colombia": ["Bogota", "Medellin", "Cali", "Barranquilla", "Cartagena"]
        },
        "latin_america_per": {
            "Peru": ["Lima", "Arequipa", "Cusco", "Trujillo", "Chiclayo"]
        },
        "latin_america_chi": {
            "Chile": ["Santiago", "Valparaiso", "Concepcion", "Antofagasta", "Temuco"]
        }
    },

    # Africa
    "africa": {
        "africa_south": {
            "South Africa": ["Johannesburg", "Cape Town", "Durban", "Pretoria", "Gqeberha"]
        },
        "africa_nigeria": {
            "Nigeria": ["Lagos", "Abuja", "Kano", "Ibadan", "Port Harcourt"]
        },
        "africa_kenya": {
            "Kenya": ["Nairobi", "Mombasa", "Kisumu", "Nakuru", "Eldoret"]
        },
        "africa_uganda": {
            "Uganda": ["Kampala", "Entebbe", "Jinja", "Mbarara", "Gulu"]
        },
        "africa_ghana": {
            "Ghana": ["Accra", "Kumasi", "Tamale", "Takoradi", "Cape Coast"]
        }
    },

    # South Asia
    "south_asia": {
        "south_asia_india": {
            "India": ["Mumbai", "Delhi", "Bengaluru", "Hyderabad", "Chennai"]
        },
        "south_asia_pakistan": {
            "Pakistan": ["Karachi", "Lahore", "Islamabad", "Faisalabad", "Peshawar"]
        },
        "south_asia_bangladesh": {
            "Bangladesh": ["Dhaka", "Chittagong", "Khulna", "Rajshahi", "Sylhet"]
        },
        "south_asia_sri_lanka": {
            "Sri Lanka": ["Colombo", "Kandy", "Galle", "Jaffna", "Negombo"]
        }
    },

    # East Asia
    "east_asia": {
        "east_asia_japan": {
            "Japan": ["Tokyo", "Osaka", "Kyoto", "Yokohama", "Sapporo"]
        },
        "east_asia_china": {
            "China": ["Beijing", "Shanghai", "Guangzhou", "Shenzhen", "Chengdu"]
        },
        "east_asia_korea": {
            "South Korea": ["Seoul", "Busan", "Incheon", "Daegu", "Daejeon"]
        }
    }
}

# =============================================================================
# GENDER DATA
# =============================================================================

GENDERS = ["Female", "Male", "Non-Binary", "Prefer Not to Say"]

# =============================================================================
# GENERATION SETTINGS
# =============================================================================

# Random Number Generator
rng = np.random.default_rng(config.RANDOM_SEED)

# Missing Rates
DATE_OF_BIRTH_MISSING_RATE = 0.03
GENDER_MISSING_RATE = 0.04
COUNTRY_MISSING_RATE = 0.02
CITY_MISSING_RATE = 0.05

# Age Range
MINIMUM_USER_AGE = 13
MAXIMUM_USER_AGE = 80

# =============================================================================
# HELPER FUNCTIONS
# =============================================================================

def is_missing(rng: np.random.Generator, missing_rate: float) -> bool:
    return rng.random() < missing_rate


def generate_email(first_name: str, last_name: str, user_number: int) -> str:
    """
    Generate a unique email address for a user.
    """

    first = first_name.lower()
    last = last_name.lower()

    return f"{first}.{last}.{user_number}@example.com"


def generate_date_of_birth(registration_date: date) -> date | None:
    """
    Generate a realistic date of birth for a user.

    Users must be at least 13 years old on their registration date
    and no older than 80.
    """

    if random.random() < DATE_OF_BIRTH_MISSING_RATE:
        return None

    latest_birth_date = registration_date - timedelta(
        days=MINIMUM_USER_AGE * 365
    )

    earliest_birth_date = registration_date - timedelta(
        days=MAXIMUM_USER_AGE * 365
    )

    return random_date(
        earliest_birth_date,
        latest_birth_date,
    )


def generate_registration_date() -> date:
    """
    Generate a user registration date between the first registration
    date and the end of the analytical observation period.
    """

    start_date = date.fromisoformat(
        config.FIRST_USER_REGISTRATION_DATE
    )

    end_date = date.fromisoformat(
        config.ANALYTICAL_END_DATE
    )

    return random_date(start_date, end_date)


def generate_is_active() -> bool:
    """
    Generate the user's active status using the configured active rate.
    """

    return random.random() < config.ACTIVE_RATES["users"]


def generate_timestamp(base_date: date) -> datetime:
    """
    Generate an audit timestamp associated with a user record.
    """

    base_datetime = datetime.combine(
        base_date,
        datetime.min.time(),
    )

    end_datetime = base_datetime + timedelta(
        hours=23,
        minutes=59,
        seconds=59,
    )

    total_seconds = int(
        (end_datetime - base_datetime).total_seconds()
    )

    random_seconds = random.randint(0, total_seconds)

    return base_datetime + timedelta(seconds=random_seconds)


# =============================================================================
# USER GENERATOR
# =============================================================================

def generate_users(count: int | None = None) -> list[dict]:
    """
    Generate synthetic user records.

    Parameters
    ----------
    count:
        Number of users to generate. If omitted, the value defined in
        config.FIXED_ROW_COUNTS["users"] is used.

    Returns
    -------
    list[dict]
        Generated user records.
    """

    if count is None:
        count = config.FIXED_ROW_COUNTS["users"]

    users = []
    region_probabilities = [0.3, 0.2, 0.2, 0.05, 0.1, 0.05, 0.05, 0.05]
    genders_f = [0.96, 0.03, 0.005, 0.005]
    genders_m = [0.03, 0.96, 0.005, 0.005]

    for user_number in range(1, count + 1):

        # Select region and subgroup keys
        region_key = rng.choice(
            list(FIRST_NAMES.keys()),
            p=region_probabilities
        )

        subgroup_key = rng.choice(
            list(FIRST_NAMES[region_key].keys())
        )

        gender_key = rng.choice(
            list(FIRST_NAMES[region_key][subgroup_key].keys())
        )

        # Select values from the existing dictionaries
        first_name = rng.choice(
            FIRST_NAMES[region_key][subgroup_key][gender_key]
        )

        last_name = rng.choice(
            LAST_NAMES[region_key][subgroup_key]
        )

        country = rng.choice(
            list(LOCATIONS[region_key][subgroup_key].keys())
        )

        city = rng.choice(
            LOCATIONS[region_key][subgroup_key][country]
        )

        # Generate the recorded gender
        if gender_key == "female":
            gender = rng.choice(GENDERS, p=genders_f)
        else:
            gender = rng.choice(GENDERS, p=genders_m)

        # Apply missingness independently
        if is_missing(rng, GENDER_MISSING_RATE):
            gender = None

        if is_missing(rng, COUNTRY_MISSING_RATE):
            country = None

        if is_missing(rng, CITY_MISSING_RATE):
            city = None
        registration_date = generate_registration_date()

        user_id = generate_uuid()

        email = generate_email(
            first_name,
            last_name,
            user_number,
        )

        created_at = generate_timestamp(registration_date)

        updated_at = created_at

        user = {
            "user_id": user_id,
            "first_name": first_name,
            "last_name": last_name,
            "email": email,
            "date_of_birth": generate_date_of_birth(
                registration_date
            ),
            "gender": gender,
            "country": country,
            "city": city,
            "registration_date": registration_date,
            "is_active": generate_is_active(),
            "created_at": created_at,
            "updated_at": updated_at,
        }

        users.append(user)

    return users