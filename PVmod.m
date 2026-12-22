function I = PVmod(V,S,T,y,Rsh,Rs,module)
%PVMOD Calculate current from the original single-diode PV equation.
% V is module voltage [V], S is irradiance [kW/m^2], T is temperature [deg C].
% y, Rsh and Rs are the diode ideality factor and resistances used by the
% original cell-scaled equation. module can override Vg, n, Voc1, Isc1, T1, Ko.

demo = nargin == 0;
if demo
    V = 0:0.01:44.8;
    S = 1;
    T = 25;
    y = 1.3265;
    Rsh = 50;
    Rs = 0.005;
end
if nargin < 7 || isempty(module), module = struct(); end

% initialize I vector
I = zeros(size(V));
% define constants and module data
K = 1.381e-23;
q = 1.6e-19;
Vg = 1.12;
n = 72;
Voc1 = 44.8;
Isc1 = 5.5;
T1 = 298;          % reference temperature [K]
Ko = 0.065 / 100;  % short-circuit current coefficient [1/deg C]
if isfield(module,'Vg'), Vg = module.Vg; end
if isfield(module,'n'), n = module.n; end
if isfield(module,'Voc1'), Voc1 = module.Voc1; end
if isfield(module,'Isc1'), Isc1 = module.Isc1; end
if isfield(module,'T1'), T1 = module.T1; end
if isfield(module,'Ko'), Ko = module.Ko; end

% set and modify some variables
Voc1 = Voc1/n;
V = V/n;
T = T+273;
IL = Isc1 * S * (1 + Ko * (T - T1));
Is1 = Isc1 / (exp(q * Voc1 / (y * K * T1)) - 1);
Is = Is1 * (T / T1)^(3/y) * exp((1/T - 1/T1)*(-q * Vg) / (y * K));

% use Newton's method
dif = Inf;
iteration = 0;
while max(abs(dif(:))) > 10^-6
    f = IL - I - Is * (exp((q*(V+I*Rs))/(y*K*T)) - 1) - (V+I*Rs)/Rsh;
    df = -1 - (q*Rs*Is) / (y*K*T) .* exp((q*(V+I*Rs))/(y*K*T)) - Rs/Rsh;
    dif = f./df;
    I = I - dif;
    iteration = iteration + 1;
    if iteration >= 100 || any(~isfinite(I(:)))
        error('PVmod:NoConvergence','Newton iteration did not converge. Check the inputs.');
    end
end
if demo
    figure('Name','PV current at STC');
    plot(V*n,I,'LineWidth',1.5);
    grid on; xlim([0 50]); ylim([0 6]);
    xlabel('Voltage V [V]'); ylabel('Current I [A]');
    title('I-V curve at STC');
end
end
