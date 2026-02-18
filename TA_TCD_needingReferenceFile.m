close all;
clear; clc;

%% Load samples and scan parameters

Total_time = 80; % total scan time

sample = 'RawSilkRandom_(95~125,60~90)_0.5resolution_2s_165';    % for original data files, headerlineIn needs to
headerlinesIn = 11;     % be counted from data or fixed in your data acquisition
%                           software
% % 
sample_ref = 'ref_air_9_50s';  % for modified data files. all the content before #spectra
% headerlinesIn = 1;             % need to be manually deleted, headerlinesIn fixed at 1 


%% Process data

[f, Ex, Ey, theta, eta, trans] = f_domain(sample,Total_time,headerlinesIn);
[f_ref, Ex_ref, Ey_ref, theta_ref, eta_ref, trans_ref] = f_domain(sample_ref,Total_time,headerlinesIn);

%%

%% Visualization

freq_min = 0.2; 
freq_max = 2.5;    % Frequency range

f_id = find(f>=freq_min & f<=freq_max);

freq = f(f_id);

figure();
for i=1:size(Ex,1)
    for j=1:size(Ex,2)
        plot(f(f_id), reshape(abs(Ex(i, j, f_id)), [], size(f_id, 1))); title(['Abs Ex'])
        hold on;
    end
end
hold off;

figure();
for i=1:size(Ey,1)
    for j=1:size(Ey,2)
        plot(f(f_id), reshape(abs(Ey(i, j, f_id)), [], size(f_id, 1))); title(['Abs Ey'])
        hold on;
    end
end
hold off;

figure();
for i=1:size(theta,1)
    for j=1:size(theta,2)
        plot(f(f_id), reshape(theta(i, j, f_id), [], size(f_id, 1))); title(['Rotation']);ylim([-10 10]);
        hold on;
    end
end
hold off;

figure();
for i=1:size(eta,1)
    for j=1:size(eta,2)
        plot(f(f_id), reshape(eta(i, j, f_id), [], size(f_id, 1))); title(['Ellipticity']);ylim([-10 10]);
        hold on;
    end
end
hold off;
figure();
imagesc(abs(Ex(:,:,73)')); axis image; title(['Ex amplitude at ', strcat(num2str(freq(73)), ' THz')]); colormap; colorbar;
%Colormap setting (+Blue -Red)
R_color_map = [ones(1, 127) 1:-1/127:0]';
G_color_map = [0:1/126:1 1:-1/127:0]';
B_color_map = [0:1/127:1 ones(1,127)]';
color_map = [R_color_map G_color_map B_color_map];

figure();
imagesc(eta(:,:,73)'); axis image; title(['Ellipticity at ',strcat(num2str(freq(73)), ' THz')]); caxis([-6 6]); colormap(color_map); colorbar;
figure();
imagesc(angle(Ex(:,:,73)')); axis image; title(['Ex phase ',strcat(num2str(freq(73)), ' THz')]); colormap(color_map); colorbar; %caxis([-1.5 -0.5]);
figure();
imagesc(trans(:,:,73)'); axis image; title(['Transmittance at ',strcat(num2str(freq(73)), ' THz')]); colormap(color_map); colorbar;
figure();
imagesc(abs(Ey(:,:,73)')); axis image; title(['Ey amplitude at ', strcat(num2str(freq(73)), ' THz')]); colormap; colorbar; colorbar;



% figure();
% for i=1:4
%     for j=1:4
%         plot(f(f_id), reshape(eta(i, j, f_id), [], size(f_id, 1))); title(['Ellipticity']);ylim([-10 10]);
%         hold on;
%     end
% end
% hold off;

% 
% for i=1:size(theta,1)
%     for j=1:size(theta,2)
%         plot(f(f_id), reshape(theta(i, j, f_id), [], size(f_id, 1))); title(['Rotation at (', num2str(i), ',', num2str(j), ')']);
%         pause;
%         disp(i);
%     end
% end
% 
% for i=1:size(eta,1)
%     for j=1:size(eta,2)
%         plot(f(f_id), reshape(eta(i, j, f_id), [], size(f_id, 1)));title(['Ellipticity at (', num2str(i), ',', num2str(j), ')']);
%         pause;
%         disp(i);
%     end
% end
% 
% x_idx = 7;
% y_idx = 7;
% plot(f(f_id), reshape(theta(x_idx, y_idx, f_id), [], size(f_id, 1))); title(['Rotation at (', num2str(x_idx), ',', num2str(y_idx), ')']);
% plot(f(f_id), reshape(eta(x_idx, y_idx, f_id), [], size(f_id, 1))); title(['Ellipticity at (', num2str(x_idx), ',', num2str(y_idx), ')']);
%% TA average
trans_avg = zeros(size(reshape(trans(1, 1, f_id), [], size(f_id, 1))));
cnt = 0;
for i=1:size(theta,1)
    for j=1:size(theta,2)
%         plot(f(f_id), reshape(trans(i, j, f_id), [], size(f_id, 1)));
%         hold on;
        trans_avg = trans_avg + reshape(trans(i, j, f_id), [], size(f_id, 1));
        cnt = cnt + 1;
    end
end
ref = mean(mean(trans_ref(:, :, f_id)));
ref = reshape(ref, [], size(f_id, 1));
trans_avg = trans_avg./cnt;

figure();
plot(f(f_id), -log(trans_avg./ref));title(['Averaged TA']);

ref_all = mean(mean(trans_ref(:, :, :)));
absorp = -log(trans./ref_all)*10/0.628;
absorp_origin = reshape(absorp, size(Ex,1)*size(Ex,2), []).';
absorp_avg = squeeze(-log(trans_avg./ref))';
absorp_std = squeeze(std(std(absorp(:,:,f_id))));

% %% Absorption
% figure();
% ref = mean(mean(trans_ref(1:size(Ex_ref,1), 1:size(Ex_ref,2), f_id)));
% ref = reshape(ref, [], size(f_id, 1));
% for i=1:size(trans,1)
%     for j=1:size(trans,2)
%         plot(f(f_id), -log(reshape(trans(i, j, f_id), [], size(f_id, 1))./ref));title(['Absorption at (', num2str(i), ',', num2str(j), ')']);
%         pause;
%         disp(i);
%     end
% end
% %% Single pixel abs
% trans_avg = reshape(trans(1, 1, f_id), [], size(f_id, 1));
% ref = mean(mean(trans_ref(1:size(Ex_ref,1), 1:size(Ex_ref,2), f_id)));
% ref = reshape(ref, [], size(f_id, 1));
% plot(f(f_id), -log(trans_avg./ref))
% 
%% Rot, Ellip, Abs
ref = mean(mean(trans_ref(1:size(Ex_ref,1), 1:size(Ex_ref,2), f_id)));
ref = reshape(ref, [], size(f_id, 1));
for i=1:size(trans,1)
    for j=1:size(trans,2)
        subplot(1,3,1); plot(f(f_id), reshape(theta(i, j, f_id), [], size(f_id, 1))); title(['Rotation at (', num2str(i), ',', num2str(j), ')']);
        subplot(1,3,2); plot(f(f_id), reshape(eta(i, j, f_id), [], size(f_id, 1)));title(['Ellipticity at (', num2str(i), ',', num2str(j), ')']);
        subplot(1,3,3); plot(f(f_id), -log(reshape(trans(i, j, f_id), [], size(f_id, 1))./ref));title(['Absorption at (', num2str(i), ',', num2str(j), ')']);
        pause;
        disp(i);
    end
end

%% TCD average
eta_avg = zeros(size(reshape(eta(1, 1, f_id), [], size(f_id, 1))));
cnt = 0;
for i=1:size(eta,1)
    for j=1:size(eta,2)
%         plot(f(f_id), reshape(theta(i, j, f_id), [], size(f_id, 1)));
%         hold on;
        eta_avg = eta_avg + reshape(eta(i, j, f_id), [], size(f_id, 1));
        cnt = cnt + 1;
    end
end
eta_avg = squeeze(eta_avg./cnt)';
figure();
plot(f(f_id), eta_avg)
eta_origin = reshape(eta, size(Ex,1)*size(Ex,2), []).';
eta_std = squeeze(std(std(eta(:,:,f_id))));
errorbar(f(f_id), eta_avg, eta_std)
%% TORD average
theta_avg = zeros(size(reshape(theta(1, 1, f_id), [], size(f_id, 1))));
cnt = 0;
for i=1:size(theta,1)
    for j=1:size(theta,2)
%         plot(f(f_id), reshape(theta(i, j, f_id), [], size(f_id, 1)));
%         hold on;
        theta_avg = theta_avg + reshape(theta(i, j, f_id), [], size(f_id, 1));
        cnt = cnt + 1;
    end
end
theta_avg = squeeze(theta_avg./cnt)';
figure();
plot(f(f_id), theta_avg)
theta_origin = reshape(theta, size(Ex,1)*size(Ex,2), []).';
theta_std = squeeze(std(std(theta(:,:,f_id))));

%% TA average (domain select)
trans_avg = zeros(size(reshape(trans(1, 1, f_id), [], size(f_id, 1))));
cnt = 0;
for i=[60 61 62 63 64 65]
    for j=[28 29 30 31 32]
%         plot(f(f_id), reshape(trans(i, j, f_id), [], size(f_id, 1)));
%         hold on;
        trans_avg = trans_avg + reshape(trans(i, j, f_id), [], size(f_id, 1));
        cnt = cnt + 1;
    end
end
ref = mean(mean(trans_ref(:, :, f_id)));
ref = reshape(ref, [], size(f_id, 1));
trans_avg = trans_avg./cnt;

figure();
plot(f(f_id), -log(trans_avg./ref));title(['Averaged TA']);

ref_all = mean(mean(trans_ref(:, :, :)));
absorp = -log(trans./ref_all);
absorp_origin = reshape(absorp, size(Ex,1)*size(Ex,2), []).';
absorp_avg = squeeze(-log(trans_avg./ref))';
absorp_std = squeeze(std(std(absorp(3:7,2:6,f_id))));

%% TCD average (domain select)
eta_avg = zeros(size(reshape(eta(1, 1, f_id), [], size(f_id, 1))));
cnt = 0;
for i=[2 11 20 29 38 47]
    for j=[32]
%         plot(f(f_id), reshape(theta(i, j, f_id), [], size(f_id, 1)));
%         hold on;
        eta_avg = eta_avg + reshape(eta(i, j, f_id), [], size(f_id, 1));
        cnt = cnt + 1;
    end
end
eta_avg = squeeze(eta_avg./cnt)';
figure();
plot(f(f_id), eta_avg)
eta_origin = reshape(eta, size(Ex,1)*size(Ex,2), []).';
eta_std = squeeze(std(std(eta(2:6,1:5,f_id))));
errorbar(f(f_id), eta_avg, eta_std)

%% TORD average (domain select)
theta_avg = zeros(size(reshape(theta(1, 1, f_id), [], size(f_id, 1))));
cnt = 0;
for i=[2 11 20 29 38 47]
    for j=[11]
%         plot(f(f_id), reshape(theta(i, j, f_id), [], size(f_id, 1)));
%         hold on;
        theta_avg = theta_avg + reshape(theta(i, j, f_id), [], size(f_id, 1));
        cnt = cnt + 1;
    end
end
theta_avg = squeeze(theta_avg./cnt)';
figure();
plot(f(f_id), theta_avg)
theta_origin = reshape(theta, size(Ex,1)*size(Ex,2), []).';
theta_std = squeeze(std(std(theta(2:6,1:5,f_id))));

%% abs(Ey) average (domain select)
Ey_avg = zeros(size(reshape(Ey(1, 1, f_id), [], size(f_id, 1))));
cnt = 0;
for i=[66 67 68 69 70]
    for j=[28 29 30 31 32]
%         plot(f(f_id), reshape(theta(i, j, f_id), [], size(f_id, 1)));
%         hold on;
        Ey_avg = Ey_avg + reshape(abs(Ey(i, j, f_id)), [], size(f_id, 1));
        cnt = cnt + 1;
    end
end
Ey_avg = squeeze(Ey_avg./cnt)';
figure();
plot(f(f_id), Ey_avg)
%% abs(Ey) average (domain select)
Ey_avg = zeros(size(reshape(Ey(1, 1, f_id), [], size(f_id, 1))));
cnt = 0;
for i=1:5
    for j=1:5
%         plot(f(f_id), reshape(theta(i, j, f_id), [], size(f_id, 1)));
%         hold on;
        Ey_avg = Ey_avg + reshape(abs(Ey(i, j, f_id)), [], size(f_id, 1));
        cnt = cnt + 1;
    end
end
Ey_avg = squeeze(Ey_avg./cnt)';
figure();
plot(f(f_id), Ey_avg)
%%
% figure();
% for i=12
%     for j=11
%         plot(f(f_id), reshape(eta(i, j, f_id), [], size(f_id, 1))); title(['Ellipticity']);ylim([-10 10]);
%         hold on;
%     end
% end
% hold off;
%%
function [f, Ex, Ey, theta, eta,intensity] = f_domain(sample_name,Total_time,headerlinesIn)

% Time domain electric field
    [pixel_map, y] = data_convert(strcat(sample_name,'_165.igtif'),headerlinesIn);  
    [~, xp] = data_convert(strcat(sample_name,'_210.igtif'),headerlinesIn); 
    [~, xn] = data_convert(strcat(sample_name,'_120.igtif'),headerlinesIn);   
    x = xp - xn;

% Sampling Constants
    L=size(y,2); % samples acquired
    T= Total_time / (L-1); % sampling period in ps
    Fs=1/T; % sampling frequency
    
% Mapping dimensions
    npix_x = max(pixel_map(:,1));
    npix_y = max(pixel_map(:,2));
    

% Frequency-domain spectrum
    f = Fs*(0:(L/2))/L;
    f = f';
    f_y =fft(y,[],2);        % Compute the Fourier transform of the signal.
    f_x =fft(x,[],2);  
    Ex2 = f_x/L;         % compute the complex Fourier transform
    Ex = Ex2(:,1:L/2+1);   % same procudure as the spectrum P1         
    Ex(:,2:end-1) = 2*Ex(:,2:end-1);
    Ey2 = f_y/L;
    Ey = Ey2(:,1:L/2+1);              
    Ey(:,2:end-1) = 2*Ey(:,2:end-1);
    
    Ex = reshape(Ex, npix_x, npix_y, []);
    Ey = reshape(Ey, npix_x, npix_y, []);
    
% transmitted intensity
    intensity = sqrt(abs(Ex).^2 + abs(Ey).^2);
    intensity = reshape(intensity, npix_x, npix_y, []);  % npix_x by npix_y by num_frequncies
    
% Stokes parameters
    S0 = (Ex).*conj(Ex) + (Ey).*conj(Ey);   
    S1 = (Ex).*conj(Ex) - (Ey).*conj(Ey);        
    S2 = (Ex).*conj(Ey) + (Ey).*conj(Ex);
    S3 = 1i*((Ex).*conj(Ey) - (Ey).*conj(Ex));
    
% polarization rotation and ellipticity
    theta = 1/2*atan2(S2, S1)/pi*180;  
    eta = 1/2*asin(S3./S0)/pi*180;  
    
    theta = reshape(theta, npix_x, npix_y, []); % npix_x by npix_y by num_frequncies
    eta = reshape(eta, npix_x, npix_y, []); % npix_x by npix_y by num_frequncies
    
end
%%
function [pixel_map, data_td] = data_convert(filename,headerlinesIn)

    delimiterIn = ' ';
    A = importdata(filename,delimiterIn,headerlinesIn);
    pixel_map = A.data(:,1:2);
    data_td = A.data(:,4:end);  % in time-domain
        
end