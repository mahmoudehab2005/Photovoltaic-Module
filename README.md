# Photovoltaic Module Model

This MATLAB project uses the original single-diode equation and Newton iteration
to calculate PV module current. It separates parameter calibration, simulation,
and the analysis of temperature and irradiance effects.

## Files

| File | Purpose |
| --- | --- |
| `calibrate_PV.m` | Searches for `y`, `Rsh`, and `Rs` using reference values. |
| `PVmod.m` | Calculates `I` for supplied `V`, `S`, `T`, and model parameters. |
| `simulate_PV.m` | Calculates and plots I-V and P-V curves for one condition. |
| `analyze_PV.m` | Compares curves across irradiance and temperature levels. |

## Run the workflow

Each MATLAB file can also be run on its own with **Run**. In that case it uses
the original example module. The standalone calibration uses a smaller grid
so it finishes faster. To use its fitted values in the other files, run the
connected workflow below.

Open the folder in MATLAB. The following example uses the reference values from
the original project. The grid search can take time with the default ranges.

```matlab
Voc_ref = 44.8;
Isc_ref = 5.5;
Vmpp_ref = 36.5;
Impp_ref = 5.1;
Pmpp_ref = 185;

[y,Rsh,Rs,fit] = calibrate_PV(Voc_ref,Isc_ref,Vmpp_ref,Impp_ref,Pmpp_ref);
disp(fit)

V = 0:0.01:Voc_ref;
S = 1;      % kW/m^2
T = 25;     % deg C
[I,P] = simulate_PV(V,S,T,y,Rsh,Rs,fit.module);

S = [0.5 1 1.5];
T = [0 25 50];
analyze_PV(V,S,T,y,Rsh,Rs,fit.module);
```

`fit.values` contains `[Voc, Isc, Vmpp, Impp, Pmpp]`. `fit.errorsPercent`
contains the corresponding percentage errors, and `fit.maximumErrorPercent`
is the score minimized by the search. Optional candidate vectors can be passed
as the sixth through eighth arguments to `calibrate_PV`.

Calibration is optional. If `y`, `Rsh`, and `Rs` are already known, pass them
directly to `PVmod`, `simulate_PV`, and `analyze_PV`. The optional `module`
structure overrides the original module data using fields `n`, `Voc1`, `Isc1`,
`T1`, `Ko`, and `Vg`. `T1` is in kelvin, `Ko` is the fractional current
coefficient per degree C, and `Vg` is in eV. Pass it as the ninth argument to
`calibrate_PV` when needed. The returned `fit.module` carries the module data
into subsequent calls.

The model uses irradiance `S` in kW/m^2 and temperature `T` in degrees C.
`Rsh` and `Rs` are the resistances in the original equation after voltage is
scaled by the number of cells. `analyze_PV` holds temperature at 25 °C for the
irradiance comparison and irradiance at 1 kW/m^2 for the temperature comparison.
Optional final arguments `S_ref` and `T_ref` change those conditions.

## Plot limits

The plots use the original project's axis limits by default. For another module,
pass a `limits` structure to change them. For `simulate_PV`, use the eighth
argument with fields `V`, `I`, and `P`. For `analyze_PV`, use the tenth
argument with fields `V`, `I_irradiance`, `P_irradiance`, `I_temperature`,
and `P_temperature`. Each field is a two-element vector such as `[0 60]`.
Pass `[]` for `S_ref` or `T_ref` to keep their defaults.

The model describes steady-state behavior. Shading, bypass diodes, and cell
mismatch are outside its scope.
