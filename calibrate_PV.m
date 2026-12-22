function [y,Rsh,Rs,fit] = calibrate_PV(Voc_ref,Isc_ref,Vmpp_ref,Impp_ref,Pmpp_ref,gammaRange,RshRange,RsRange,module)
%CALIBRATE_PV Find y, Rsh and Rs by the original grid search at STC.
% Reference values are in V, A and W. Search ranges are vectors of candidates.
% The optional module structure is passed to PVmod. Voc1 and Isc1 default to
% the supplied reference values when they are not set in module.

demo = nargin == 0;
if demo
    Voc_ref = 44.8; Isc_ref = 5.5;
    Vmpp_ref = 36.5; Impp_ref = 5.1; Pmpp_ref = 185;
    % A smaller grid keeps the standalone example quick to run.
    gammaRange = linspace(1,2,10);
    RshRange = linspace(50,800,10);
    RsRange = linspace(0.005,0.02,10);
    module = struct();
else
    if nargin < 6 || isempty(gammaRange), gammaRange = linspace(1,2,50); end
    if nargin < 7 || isempty(RshRange), RshRange = linspace(50,800,50); end
    if nargin < 8 || isempty(RsRange), RsRange = linspace(0.005,0.02,50); end
    if nargin < 9 || isempty(module), module = struct(); end
end
if ~isfield(module,'Voc1'), module.Voc1 = Voc_ref; end
if ~isfield(module,'Isc1'), module.Isc1 = Isc_ref; end

V = 0:0.01:(1.05*Voc_ref);
S = 1;
T = 25;
best_vals = zeros(1,5);
best_errs = zeros(1,5);
best_err = Inf;
best_y = NaN;
best_Rsh = NaN;
best_Rs = NaN;
for y = gammaRange(:).'
    for Rsh = RshRange(:).'
        for Rs = RsRange(:).'
            I = PVmod(V,S,T,y,Rsh,Rs,module);
            P = I.*V;
            [~,VocIndex] = min(abs(I));
            Voc = V(VocIndex);
            Isc = I(1);
            [Pmpp,mppIndex] = max(P);
            Vmpp = V(mppIndex);
            Impp = I(mppIndex);
            err_Voc  = abs(Voc  - Voc_ref)  / Voc_ref  * 100;
            err_Isc  = abs(Isc  - Isc_ref)  / Isc_ref  * 100;
            err_Vmpp = abs(Vmpp - Vmpp_ref) / Vmpp_ref * 100;
            err_Impp = abs(Impp - Impp_ref) / Impp_ref * 100;
            err_Pmpp = abs(Pmpp - Pmpp_ref) / Pmpp_ref * 100;
            max_err = max([err_Voc,err_Isc,err_Vmpp,err_Impp,err_Pmpp]);
            if max_err < best_err
                best_vals = [Voc,Isc,Vmpp,Impp,Pmpp];
                best_errs = [err_Voc,err_Isc,err_Vmpp,err_Impp,err_Pmpp];
                best_err = max_err;
                best_y = y;
                best_Rsh = Rsh;
                best_Rs = Rs;
            end
        end
    end
end
y = best_y;
Rsh = best_Rsh;
Rs = best_Rs;
fit.values = best_vals; % [Voc, Isc, Vmpp, Impp, Pmpp]
fit.errorsPercent = best_errs;
fit.maximumErrorPercent = best_err;
fit.module = module;
if demo
    fprintf('y = %.4f, Rsh = %.2f, Rs = %.5f\n',y,Rsh,Rs);
    fprintf('Maximum relative error = %.2f%%\n',fit.maximumErrorPercent);
    disp('Values [Voc, Isc, Vmpp, Impp, Pmpp]:');
    disp(fit.values);
end
end
