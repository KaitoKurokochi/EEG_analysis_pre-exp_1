%% default for my project
% prj_path = '/Users/kurokochikaito/workspace/2025_eeg_analysis/EEG_Analysis_using_fieldtrip'; %project path (for mac)
prj_root_path = 'C:\Users\kaito\workspace\2025_EEG_Analysis\EEG_Analysis_using_fieldtrip'; %project path (for windows)
cd(prj_root_path);

prj_name = 'pre-exp_1'; % adjust to project name

rawdata_path = fullfile(prj_root_path, 'rawdata', prj_name); % rawdata directory
result_path = fullfile(prj_root_path, 'results', prj_name); % result
addpath(fullfile(prj_root_path, 'code')); % code directory 

%% read data
hdrfile = fullfile(rawdata_path, 'Kurokochi_Pre_exp_1_2025-10-14_18-13-18.vhdr');

cfg = [];
cfg.dataset = hdrfile;
cfg.continuous = 'yes';
EEG = ft_preprocessing(cfg);

%% filtering 
cfg = [];
cfg.hpfilter  = 'yes'; cfg.hpfreq = 1;
cfg.lpfilter  = 'yes'; cfg.lpfreq = 30;
cfg.hpfilttype = 'firws';
cfg.lpfilttype = 'firws';
EEG_filt = ft_preprocessing(cfg, EEG);

%% ICA 
restoredefaultpath; rehash toolboxcache
addpath('C:\Users\kaito\fieldtrip'); ft_defaults
addpath('C:\Users\kaito\Documents\MATLAB\eeglab2025.0.0');

cfg        = [];
cfg.channel = {'all', '-EOG'};
cfg.method = 'runica';
cfg.runica.pca = 20;

comp = ft_componentanalysis(cfg, EEG_filt);

%% show ICA result on GUI
figure;
cfg = [];
cfg.component = [1:10];
cfg.layout    = 'easycapM11.mat';
ft_topoplotIC(cfg, comp);

cfg = [];
cfg.channel = [1:20];
cfg.viewmode = 'component';
cfg.layout = 'easycapM11.mat';
ft_databrowser(cfg, comp);

%% Remove noise components
cfg = [];
cfg.component = [1, 2, 9, 10]; % components to remove
EEG_clear = ft_rejectcomponent(cfg, comp, EEG_filt);

%% show the result
cfg = [];
cfg.viewmode = 'vertical';
cfg.blocksize  = 10;
cfg.channel    = 'all';
ft_databrowser(cfg, EEG_clear);

%% save 
save(fullfile(result_path, 'preprocessed_2.mat'), 'EEG_clear', '-v7.3') 
