import numpy as np

dict_1 = {
    "fruits": ["apple", "banana", "orange"],
    "vegetables": ["carrot", "lettuce", "brocoli"],
}

dict_2 = {
    "fruits": ["watermelon", "lemon", "raspberry"],
    "vegetables": ["celery", "cabbage", "spinach"],
}

final = []

for category in dict_1:
    temp = []
    selected = {}
    items = []

    for item in dict_1[category]:
        temp.append(item)

    while len(temp) > 0:
        item_1 = np.random.choice(temp)
        item_2_key = np.random.choice(list(dict_2.keys()))

        if category == item_2_key:
            items.append(item_1)
            items.append(np.random.choice(dict_2[item_2_key]))
            temp.remove(item_1)
        else:
            continue

    selected[category] = items
    final.append(selected)

for item in final:
    print(item)
