import sys

infile = sys.argv[1]
outfile = sys.argv[2]

with open(infile) as f:
        raw = [line.strip().split() for line in f]
n = int(raw[0][0])
lines=raw[1:]
labels = [line[0] for line in lines]

matrix = [[0.0]*n for _ in range(n)]
for i, line in enumerate(lines):
        for j, val in enumerate(line[1:]):
                dist = float(val)
                matrix[i][j] = dist
                matrix[j][i] = dist

with open(outfile, "w") as out:
        out.write(f"{n}\n")
        for i in range(n):
                label = labels[i].replace(" ", "_")
                row = " ".join(f"{matrix[i][j]:.6f}" for j in range(n))
                out.write(f"{label} {row}\n")




