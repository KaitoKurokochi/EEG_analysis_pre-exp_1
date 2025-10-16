%% default for my project
% prj_path = '/Users/kurokochikaito/workspace/2025_eeg_analysis/EEG_Analysis_using_fieldtrip'; %project path (for mac)
prj_root_path = 'C:\Users\kaito\workspace\2025_EEG_Analysis\EEG_analysis_pre-exp_1'; %project path (for windows)
cd(prj_root_path);

prj_name = 'pre-exp_1'; % adjust to project name

rawdata_path = fullfile(prj_root_path, 'rawdata', prj_name); % rawdata directory
result_path = fullfile(prj_root_path, 'results', prj_name); % result
addpath(fullfile(prj_root_path, 'code')); % code directory 

%% read data (check file name)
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
bad_comps = [1, 2, 8, 9, 10]; % components to remove

%% make epochs
cfg = [];
cfg.dataset = hdrfile;
cfg.trialdef.eventtype = 'Stimulus';
cfg.trialdef.eventvalue = {'s2'};
cfg.trialdef.prestim = 0.5;
cfg.trialdef.poststim = 1.0;
cfg = ft_definetrial(cfg);
EEG_s2 = ft_preprocessing(cfg); % fastball

cfg = [];
cfg.dataset = hdrfile;
cfg.trialdef.eventtype = 'Stimulus';
cfg.trialdef.eventvalue = {'s4'};
cfg.trialdef.prestim = 0.5;
cfg.trialdef.poststim = 1.0;
cfg = ft_definetrial(cfg);
EEG_s4 = ft_preprocessing(cfg); % slider

%% apply IC label
cfg = [];
cfg.component = bad_comps;
cfg.unmixing  = comp.unmixing;
cfg.topolabel = comp.topolabel;
EEG_s2 = ft_rejectcomponent(cfg, comp, EEG_s2);
EEG_s4 = ft_rejectcomponent(cfg, comp, EEG_s4);
 
%% baseline correlation
cfgb = [];
cfgb.baseline = [-0.2 0];
EEG_s2= ft_timelockbaseline(cfgb, EEG_s2);
EEG_s4 = ft_timelockbaseline(cfgb, EEG_s4);

%% average wave (choose the channel to inspect)
cfgtl = [];
cfgtl.keeptrials = 'no'; 
erp_s2 = ft_timelockanalysis(cfgtl, EEG_s2);
erp_s4 = ft_timelockanalysis(cfgtl, EEG_s4);

%% fig
cfgp = [];
cfgp.channel = 'Cz';  
cfgp.xlim = [-0.5 1.0];
figure; 
ft_singleplotER(cfgp, erp_s2, erp_s4);
legend({'fastball','slider'});
xlabel('Time (s)'); ylabel('Amplitude (\muV)');
title('ERP comparison at Cz (s2 vs s4)');

cfgp = [];
cfgp.channel = 'Cz';  
cfgp.xlim = [-0.5 0.6];
figure; 
ft_singleplotER(cfgp, erp_s2, erp_s4);
legend({'fastball','slider'});
xlabel('Time (s)'); ylabel('Amplitude (\muV)');
title('ERP comparison at Cz (s2 vs s4)');
