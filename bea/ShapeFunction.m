classdef (Abstract) ShapeFunction < handle & matlab.mixin.Heterogeneous
% ShapeFunction: generic shape function class
%
% Author: Paulo Pagliosa
% Last revision: 07/06/2026
%
% Description
% ===========
% The abstract class ShapeFunction encapsulates the behavior of
% generic shape functions associated with the nodes of an element.
% The class defines methods for evaluating the shape functions and
% their derivatives given the parametric coordinates of a point,
% interpolating nodal values at a point, and computing the normal
% at a point.
%
% See also: Element

%% Public constant properties
properties (Constant)
  eps = 1e-10;
end

%% Public methods
methods (Abstract)
  N = eval(this, u, v);
  % Evaluates the shape functions at (U,V)
  [Du, Dv, N] = diff(this, u, v);
  % Evaluates the derivatives of the shape functions at (U,V)
end

methods
  function b = isRational(~)
  % Returns true if the shape functions are rational, i.e., if they
  % admit nodal weights other than one (default; overridden by the
  % polynomial shape functions). For rational shape functions, the
  % position is projected by dividing by the interpolated weight,
  % whose value is one only up to the precision of the element matrix
  % even when all the nodal weights are one
    b = true;
  end

  function p = project(this, x)
  % Projects the interpolated homogeneous point X = [x y z w] to 3D:
  % divides by W if the shape functions are rational
    if this.isRational
      p = x(1:3) / x(4);
    else
      p = x(1:3);
    end
  end

  function [x, N] = interpolate(this, x, u, v)
  % Interpolates nodal values X at (U,V)
    N = this.eval(u, v);
    x = ShapeFunction.weightedSum(x, N);
  end

  function [xu, xv, xp] = computeTangents(this, x, u, v)
  % Computes the tangents and position at (U,V).
  % The input parameter X is assumed to be nodal positions and weights
  % (homogeneous coordinates). If the shape functions are rational,
  % the derivatives follow from the quotient rule; otherwise, the surface
  % is polynomial (see isRational and project)
    [Du, Dv, N] = this.diff(u, v);
    xp = ShapeFunction.weightedSum(x, N);
    xu = ShapeFunction.weightedSum(x, Du);
    xv = ShapeFunction.weightedSum(x, Dv);
    if this.isRational
      wp = 1 / xp(4);
      xp = xp(1:3) * wp;
      xu = (xu(1:3) - xu(4) * xp) * wp;
      xv = (xv(1:3) - xv(4) * xp) * wp;
    else
      xp = xp(1:3);
      xu = xu(1:3);
      xv = xv(1:3);
    end
  end

  function [g, xu, xv, xp] = computeGradient(this, x, u, v)
  % Computes the gradient, tangents, and position at (U,V).
  % The input parameter X is assumed to be nodal positions and weights
    [xu, xv, xp] = this.computeTangents(x, u, v);
    g = cross(xu, xv);
    if g * g' <= this.eps
      warning('%s: zero normal at (%f,%f)\n', class(this), u, v);
    end
  end
end

%% Protected static methods
methods (Static, Access = protected)
  function x = weightedSum(x, w)
    x = sum(x .* w);
  end
end

end % ShapeFunction
