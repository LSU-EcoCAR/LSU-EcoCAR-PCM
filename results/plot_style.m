function s= plot_style()
s.colors= lines(4);
s.lw=1.5;
s.fs=11;

s.labels = struct('spd','Speed (m/s)','soc','SOC (%)', ...
            'v','Battery Voltage (V)','i','Battery Current (A)', ...
             'trq','Torque (N·m)','fuel','Fuel (g)');

end %funct end