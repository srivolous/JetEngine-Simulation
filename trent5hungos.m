function airbus350dash()

    fig = uifigure('Name', 'SRIVOLOUS JET PROPULSION LABORATORY', 'Position', [100 100 450 400]);
    
    thrustLabel = uilabel(fig, ...
        'Position', [50 250 350 100], ...
        'Text', 'cold and dark', ...
        'FontSize', 16, ...
        'FontWeight', 'bold');

    slider = uislider(fig, ...
        'Position', [50 150 350 3], ...
        'Limits', [0 100], ...
        'Value', 0);
    
    uilabel(fig, 'Position', [50 170 100 20], 'Text', 'Throttle Position (%)', 'FontWeight', 'bold');
    slider.ValueChangedFcn = @(src, event) trent(src.Value, thrustLabel);
    trent(0, thrustLabel);
end


%throttle = 100;
function trent(throttle,metrics)
    BPR = 7.5;
    fa = 40 + (throttle/100)*40; %kg
    core = fa/BPR;
    bypass = fa - core;
    FPR = 1.6;
    current_pr = 8 + (throttle/100)*28;
    core_compressor_ratio = current_pr/FPR; %36 is the pressure ratio of the engine
    %entry
    T1 = 288.15; %in kelvins
    p1 = 101325; %in pascals
  
    gamma = 1.4; 
    Cp = 1005; %J/kg*K
    M = (throttle/100) *0.25; %mach 0.25 is our v1
    pr = 8 + (throttle/100)*5; %pressure ratio p2/p1
    
    T1_ram = T1*(1+0.2*M^2);
    p1_ram = p1*(1+0.2*M^2)^(3.5);
    
    p1_exit = p1_ram * FPR;
    T1_exit = T1_ram * FPR^((gamma-1)/gamma);
 
    % compressor
    p2 = p1_exit*core_compressor_ratio;
    T2 = T1_exit*(core_compressor_ratio)^((gamma-1)/gamma);
    fprintf("Station 1: Temperature: %.2f \n",T1);
    fprintf("Station 1: Pressure: %.2f \n",p1);
    fprintf("Station 2: Temperature: %.2f \n",T2);
    fprintf("Station 2: Pressure: %.2f \n",p2);
    %combustion
    p3 = p2; %same pressure as the air exiting the compressors
    T3 = 1000 + (throttle/100)+850; %K max tempreture the metal can withstand
    %turbine
    %T4 = T3 - T1 + T2; % cp[t1-t2] = cp[t3 - t4] the energy used to
    %compress air = energy used to spin the turbine (for a single shaft engine)
    T4 = T3 - ((T2-T1_exit)+BPR*(T1_exit-T1_ram)); %core compressor work + bpr * work done by fan
    p4 = p3 * ((T4/T3)^(gamma/(gamma-1)));
    fprintf("Station 3: Temperature: %.2f \n", T3);
    fprintf("Station 3: Pressure: %.2f \n", p3);
    fprintf("Station 4: Temperature: %.2f \n", T4);
    fprintf("Station 4: Pressure: %.2f \n", p4);
    brayton_efficiency = 1 - (1/((p2/p1)^((gamma-1)/gamma)));
    fprintf("Brayton Efficiency %.2f \n",brayton_efficiency);
    %nozzle
    p5 = p1; %outside air pressure is same as the entry
    T5 = T4 * (p5/p4)^((gamma - 1) / gamma);
    v = sqrt(2*Cp*(T4-T5));
    fprintf("Station 5: Temperature: %.2f \n",T5);
    fprintf("Station 5: Pressure: %.2f \n",p5);
    fprintf("Station 5: Velocity: %.2f \n", v);
    V_sound = sqrt(gamma * 287 * T1);
    vflight = M * V_sound;
    %vflight = 0; %assuming plane is stationary
    thrust_bypass = sqrt(2*Cp*(T4-T5));
    thrust = fa*(v - vflight) + thrust_bypass;
    fprintf("THRUST %.2f \n",thrust);
    fprintf('Flight Speed:      %.1f knots (Mach %.2f)\n', vflight * 1.94, M);
    metrics.Text = sprintf(...
        ['THROTTLE: %.0f %%\n\n' ...
         'Flight Speed: %.1f knots\n' ...
         'Combustor Fire (T3): %.1f K\n' ...
         'Exhaust Jet Velocity: %.1f m/s\n\n' ...
         'TOTAL NET THRUST: %.1f Newtons'], ...
        throttle, vflight * 1.94, T3, v, thrust);
    return
end
