file = "example_input.txt"
file = "input_part1.txt"

neighbours = {}

with open(file, "r") as fin:
    for line in fin:
        light, neighbour = line.rstrip().split("-")
        for n in neighbour.split(","):
            neighbours.setdefault(light, []).append(n)
            neighbours.setdefault(n, []).append(light)

# print(neighbours)
# print(len(neighbours))

corners = []
edges = []
middles = []

for i in neighbours:
#    print(i)
    if len(neighbours[i]) == 2:
        corners.append(i)
    elif len(neighbours[i]) == 3:
        edges.append(i)
    elif len(neighbours[i]) == 4:
        middles.append(i)

# print(f"corners: {corners}")
# print(f"edges: {edges}")
# print(f"middles: {middles}")

corner = corners[0]
# print("corner = ", corner)

grid = [
    [corner]
]

last = grid[0][0]
# print("last = ", last)
row = grid[0]

visited = {corner}

n = len(edges) // 4 + 2
for i in range(1, n):
    for edge in edges:
        if edge in neighbours[last] and edge not in visited:
            row.append(edge)
            last = edge
            visited.add(edge)
            break
    if i >= 3: # not perfect
        for corner in corners:
            if corner in neighbours[last] and corner not in visited:
                row.append(corner)
                visited.add(corner)
                break

# print(row)
# print(len(row))

for i in range(n-1):
    grid.append([])

best_corner = grid[0][0]
# has two paths
# first path is grid[0]
# find second path:

row = [grid[0][0]]
visited = {grid[0][0], grid[0][1]}
last = grid[0][0]
for i in range(1, n):
    for edge in edges:
        if edge in neighbours[last] and edge not in visited:
            row.append(edge)
            last = edge
            visited.add(edge)
            break
    if i >= 3: # not perfect
        for corner in corners:
            if corner in neighbours[last] and corner not in visited:
                row.append(corner)
                visited.add(corner)
                break

# print(row)

for i in range(1, len(row)):
    grid[i].append(row[i])

# print(grid)

visited = {i for i in grid[0]}
for i in grid:
    visited.add(i[0])

for row in range(1, len(grid)-1):
    new_row = grid[row]
    for col in range(1, len(grid[0])-1):
        above = grid[row-1][col]
        left = grid[row][col-1]
        
        if col != len(grid[0]):
            # search in middles
            for middle in middles:
                if middle in neighbours[left] and middle in neighbours[above] and middle not in visited:
                    new_row.append(middle)
                    visited.add(middle)
                    break
        elif col == len(grid[0]):
            # search in edges
            for edge in edges:
                if edge in neighbours[left] and edge in neighbours[above] and edge not in visited:
                    visited.add(edge)
                    new_row.append(edge)
                    break
        elif row == len(grid):
            if col == len(grid[0]):
                # search in corners
                for corner in corners:
                    if corner in neighbours[left] and corner in neighbours[above] and corner not in visited:
                        visited.add(corner)
                        new_row.append(corner)
                        break
            else:
                # search in edges
                for edge in edges:
                    if edge in neighbours[left] and edge in neighbours[above] and edge not in visited:
                        visited.add(edge)
                        new_row.append(edge)
                        break
        else:
            print("no match found!")
            print(f"{row = }")
            print(f"{col = }")
            break

print(grid[len(grid)//2][len(grid)//2])
