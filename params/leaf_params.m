%% leaf_params.m
% Parameters for the Nissan Leaf (ZE1, 40 kWh) digital twin prototype.
% Run this script BEFORE every simulation: it creates the struct "leaf".
%
% IMPORTANT: Values marked [VERIFY] are from memory / typical published data.
% Check them against the manufacturer datasheet or ORNL/Argonne reports
% and write the source into docs/assumptions.md.

leaf = struct();

%% --- Environment ---
leaf.g      = 9.81;      % [m/s^2] gravity
leaf.rho    = 1.20;      % [kg/m^3] air density (20 C, sea level)
leaf.T_amb  = 25;        % [degC] ambient temperature (used from Day 5)
leaf.theta  = 0;         % [rad] road slope (0 = flat); uphill tests change this

%% --- Vehicle body ---
leaf.m_curb = 1580;      % [kg] curb mass [VERIFY]
leaf.m_load = 100;       % [kg] driver + test load (WLTP-style)
leaf.m      = leaf.m_curb + leaf.m_load;   % [kg] total mass
leaf.Cd     = 0.28;      % [-] drag coefficient [VERIFY]
leaf.A      = 2.30;      % [m^2] frontal area [VERIFY]
leaf.inertia_factor = 1.05; % [-] equivalent mass factor for rotating parts (assumption)
leaf.m_eff  = leaf.m * leaf.inertia_factor; % [kg] effective mass for acceleration

%% --- Tyres / wheels (215/50 R17) ---
leaf.r_wheel = 0.316;    % [m] dynamic rolling radius [VERIFY]
leaf.Crr     = 0.010;    % [-] rolling resistance coefficient (assumption)
leaf.mu_peak = 0.9;      % [-] peak road friction (dry asphalt, used for traction test)

%% --- Drivetrain ---
leaf.gear_ratio = 8.193; % [-] single-speed reduction incl. final drive [VERIFY]
leaf.eta_gear   = 0.97;  % [-] gearbox efficiency (assumption)
leaf.eta_drive  = 0.90;  % [-] simple overall drivetrain efficiency for Day 1 only

%% --- Motor (PMSM) ---
leaf.motor.P_peak   = 110e3;  % [W]  peak power [VERIFY]
leaf.motor.T_peak   = 320;    % [Nm] peak torque [VERIFY]
leaf.motor.n_max    = 10390;  % [rpm] max speed [VERIFY]
leaf.motor.w_base   = leaf.motor.P_peak / leaf.motor.T_peak; % [rad/s] approx base speed
leaf.motor.n_base   = leaf.motor.w_base * 60/(2*pi);         % [rpm]

%% --- Battery ---
leaf.batt.E_nom     = 40e3 * 3600;  % [J] nominal energy (40 kWh) [VERIFY usable energy]
leaf.batt.Ns        = 96;           % [-] cells in series (modules)  [VERIFY]
leaf.batt.Np        = 2;            % [-] parallel strings            [VERIFY]
leaf.batt.V_nom     = 350;          % [V] nominal pack voltage        [VERIFY]
leaf.batt.Q_Ah      = (40e3)/leaf.batt.V_nom;  % [Ah] pack capacity
leaf.batt.R_int     = 0.10;         % [Ohm] pack internal resistance (assumption, tune later)
leaf.batt.SOC_init  = 0.95;         % [-] initial state of charge

%% --- Auxiliaries ---
leaf.P_aux = 500;        % [W] constant auxiliary load (assumption; climate raises it)

%% --- Reference data for validation (Day 3) ---
leaf.ref.range_WLTP_km = 270;   % [km] official WLTP combined range [VERIFY]

%% --- Derived values (handy for checks) ---
leaf.F_roll = leaf.Crr * leaf.m * leaf.g;            % [N] flat-road rolling force
leaf.k_drag = 0.5 * leaf.rho * leaf.Cd * leaf.A;     % [N/(m/s)^2] drag coefficient
leaf.k_trac = leaf.gear_ratio * leaf.eta_drive / leaf.r_wheel; % [1/m] motor torque -> wheel force

fprintf('Leaf parameters loaded. Mass %.0f kg, base speed %.0f rpm.\n', ...
        leaf.m, leaf.motor.n_base);
