import 'dart:collection';
import 'package:word_crush/domain/models/position.dart';
import 'package:word_crush/domain/models/word_match.dart';

class WordCounter {
  static List<WordMatch> getIndependentSet(List<WordMatch> matches) {
    if (matches.isEmpty) return [];

    final List<Set<Position>> pathSets = matches.map((m) => m.path.toSet()).toList();
    final int n = matches.length;

    final List<Set<int>> graph = List.generate(n, (_) => HashSet<int>());
    
    for (int i = 0; i < n; i++) {
      for (int j = i + 1; j < n; j++) {
        if (pathSets[i].any((p) => pathSets[j].contains(p))) {
          graph[i].add(j);
          graph[j].add(i);
        }
      }
    }

    final List<WordMatch> independentSet = [];
    final Set<int> remainingVertices = HashSet<int>.from(Iterable.generate(n));

    while (remainingVertices.isNotEmpty) {
      int bestVertex = -1;
      int minDegree = n + 1;

      for (final v in remainingVertices) {
        int degree = 0;
        for (final neighbor in graph[v]) {
          if (remainingVertices.contains(neighbor)) degree++;
        }

        if (degree < minDegree) {
          minDegree = degree;
          bestVertex = v;
        } else if (degree == minDegree) {
          if (matches[v].word.length > matches[bestVertex].word.length) {
            bestVertex = v;
          } else if (matches[v].word.length == matches[bestVertex].word.length) {
            if (matches[v].word.compareTo(matches[bestVertex].word) < 0) {
              bestVertex = v;
            }
          }
        }
      }

      independentSet.add(matches[bestVertex]);

      final neighborsToRemove = graph[bestVertex]
          .where((neighbor) => remainingVertices.contains(neighbor))
          .toList();
          
      remainingVertices.remove(bestVertex);
      for (final neighbor in neighborsToRemove) {
        remainingVertices.remove(neighbor);
      }
    }

    return independentSet;
  }

  static int count(List<WordMatch> matches) {
    return getIndependentSet(matches).length;
  }
}
