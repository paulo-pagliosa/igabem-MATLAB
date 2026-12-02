function [colors, count, sets] = meshColoring(mesh, check)
% Colors the elements of a mesh
%
% Author: Paulo Pagliosa
% Last revision: 01/11/2024
%
% Input
% =====
% MESH: mesh to be colored
% CHECK: check flag (default: FALSE)
%
% Output
% ======
% COLORS: NEx1 array where COLORS(I) is the color of the I-th element
% of MESH, I in [1:NE]
% COUNT: NCx1 array where the COUNT(I) is the number of elements with
% the I-th color, I in [1:NC]
% SETS: NCx1 cell array where SETS{I} is a COUNT(I)x1 array with the ids
% of the elements colored with I in [1:NC]
%
% Description
% ===========
% Colors the elements of MESH as described in Section 6.3 of the paper.
%
% See also: Mesh
  assert(isa(mesh, 'Mesh'), 'Mesh expected');
  ns = mesh.shellCount;
  firstShellElement = zeros(ns, 1);
  ne = mesh.elementCount;
  % Get the first element of each sub-mesh
  for i = ne:-1:1
    element = mesh.elements(i);
    firstShellElement(element.shell.id) = element.id;
  end
  colors = -ones(ne, 1);
  nodeElements = mesh.nodeElements;
  count = zeros(ne, 1);
  % Compute the colors for the elements of each sub-mesh, starting from
  % its first element. Elements not reached from the first element of
  % their sub-mesh (e.g., a sub-mesh with disconnected parts) are then
  % colored starting from each of them
  seeds = [firstShellElement(firstShellElement > 0); (1:ne)'];
  for k = 1:numel(seeds)
    id = seeds(k);
    if colors(id) ~= -1
      continue;
    end
    queue = Queue;
    queue.add(id);
    while ~queue.isEmpty
      id = queue.remove;
      if colors(id) ~= -1
        continue;
      end
      used_colors = false(ne, 1);
      u = horzcat(nodeElements{mesh.elements(id).nodeIds});
      u = u(u ~= id);
      queue.add(u);
      for i = 1 : numel(u)
        c = colors(u(i));
        if c ~= -1
          used_colors(c) = true;
        end
      end
      c = find(used_colors == false, 1);
      if isempty(c)
        disp(used_colors);
        disp(colors(u));
        error('Error: no color for element %d', id);
      end
      colors(id) = c;
      count(c) = count(c) + 1;
    end
  end
  count = count(count > 0);
  nc = numel(count);
  % Every element must have exactly one color
  assert(all(colors > 0) && sum(count) == ne, '**Uncolored elements');
  fprintf('**DONE (%d colors)\n', nc);
  if nargin > 1 && check
    % No two elements sharing a node can have the same color
    for i = 1:numel(nodeElements)
      c = colors(unique(nodeElements{i}));
      assert(numel(unique(c)) == numel(c), '**Bad colors (node %d)', i);
    end
    disp('Elements by color:');
    disp(count);
  end
  if nargout > 2
    sets = cell(nc, 1);
    for i = 1:nc
      sets{i} = find(colors == i);
    end
  end
end
