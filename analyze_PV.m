function analyze_PV(V,S,T,y,Rsh,Rs,module,S_ref,T_ref,limits)
%ANALYZE_PV Compare irradiance and temperature effects on I-V and P-V curves.
% S and T are vectors of levels. S_ref and T_ref are held constant in the
% temperature and irradiance comparisons, respectively (defaults 1 and 25).
if nargin == 0
    V = 0:0.01:50;
    S = [0.5 1 1.5]; T = [0 25 50];
    y = 1.3265; Rsh = 50; Rs = 0.005;
end
if nargin < 7 || isempty(module), module = struct(); end
if nargin < 8 || isempty(S_ref), S_ref = 1; end
if nargin < 9 || isempty(T_ref), T_ref = 25; end
if nargin < 10 || isempty(limits), limits = struct(); end
if ~isfield(limits,'V'), limits.V = [0 50]; end
if ~isfield(limits,'I_irradiance'), limits.I_irradiance = [0 9]; end
if ~isfield(limits,'P_irradiance'), limits.P_irradiance = [0 300]; end
if ~isfield(limits,'I_temperature'), limits.I_temperature = [0 6]; end
if ~isfield(limits,'P_temperature'), limits.P_temperature = [0 210]; end

% Irradiance changes at constant temperature
figure('Name','Effect of Irradiance');
for i = 1:length(S)
    I = PVmod(V,S(i),T_ref,y,Rsh,Rs,module);
    P = I.*V;
    subplot(1,2,1);
    plot(V,I,'LineWidth',1.5,'DisplayName',sprintf('S = %g kW/m^2',S(i)));
    hold on;
    subplot(1,2,2);
    plot(V,P,'LineWidth',1.5,'DisplayName',sprintf('S = %g kW/m^2',S(i)));
    hold on;
end
subplot(1,2,1);
grid on; xlim(limits.V); ylim(limits.I_irradiance);
xlabel('Voltage V [V]'); ylabel('Current I [A]');
title(sprintf('I-V curve (T = %g °C)',T_ref)); legend('show','Location','southwest');
subplot(1,2,2);
grid on; xlim(limits.V); ylim(limits.P_irradiance);
xlabel('Voltage V [V]'); ylabel('Power P [W]');
title(sprintf('P-V curve (T = %g °C)',T_ref)); legend('show','Location','northwest');

% Temperature changes at constant irradiance
figure('Name','Effect of Temperature');
for i = 1:length(T)
    I = PVmod(V,S_ref,T(i),y,Rsh,Rs,module);
    P = I.*V;
    subplot(1,2,1);
    plot(V,I,'LineWidth',1.5,'DisplayName',sprintf('T = %g °C',T(i)));
    hold on;
    subplot(1,2,2);
    plot(V,P,'LineWidth',1.5,'DisplayName',sprintf('T = %g °C',T(i)));
    hold on;
end
subplot(1,2,1);
grid on; xlim(limits.V); ylim(limits.I_temperature);
xlabel('Voltage V [V]'); ylabel('Current I [A]');
title(sprintf('I-V curve (S = %g kW/m^2)',S_ref)); legend('show','Location','southwest');
subplot(1,2,2);
grid on; xlim(limits.V); ylim(limits.P_temperature);
xlabel('Voltage V [V]'); ylabel('Power P [W]');
title(sprintf('P-V curve (S = %g kW/m^2)',S_ref)); legend('show','Location','northwest');
end
