function [I,P] = simulate_PV(V,S,T,y,Rsh,Rs,module,limits)
%SIMULATE_PV Plot I-V and P-V curves for one operating condition.
% V [V], S [kW/m^2], T [deg C]. Use calibrated or known y, Rsh and Rs.
if nargin == 0
    V = 0:0.01:44.8;
    S = 1; T = 25;
    y = 1.3265; Rsh = 50; Rs = 0.005;
end
if nargin < 7 || isempty(module), module = struct(); end
if nargin < 8 || isempty(limits), limits = struct(); end
if ~isfield(limits,'V'), limits.V = [0 50]; end
if ~isfield(limits,'I'), limits.I = [0 6]; end
if ~isfield(limits,'P'), limits.P = [0 200]; end
I = PVmod(V,S,T,y,Rsh,Rs,module);
P = I.*V;

figure('Name','PV characteristics');
subplot(1,2,1);
plot(V,I,'LineWidth',1.5);
grid on; xlim(limits.V); ylim(limits.I);
xlabel('Voltage V [V]'); ylabel('Current I [A]');
title(sprintf('I-V curve (S = %g kW/m^2, T = %g °C)',S,T));
subplot(1,2,2);
plot(V,P,'LineWidth',1.5);
grid on; xlim(limits.V); ylim(limits.P);
xlabel('Voltage V [V]'); ylabel('Power P [W]');
title(sprintf('P-V curve (S = %g kW/m^2, T = %g °C)',S,T));
end
