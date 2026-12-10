export const ALGORITHMS = {
  astar: {
    label: "A*",
    desc: "Uses a distance heuristic to reach the destination while exploring fewer nodes.",
  },
  ucs: {
    label: "UCS",
    desc: "Uniform Cost Search expands the cheapest path first. Optimal, but explores more nodes.",
  },
  bfs: {
    label: "BFS",
    desc: "Breadth-First Search finds the fewest road segments, not always the shortest distance.",
  },
};