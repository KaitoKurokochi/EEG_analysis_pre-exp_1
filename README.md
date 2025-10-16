# EEG_Analysis_using_fieldtrip
My EEG analysis code with using fieldtrip -> [link](https://github.com/fieldtrip/fieldtrip)

# how to use fieldtrip in Matlab 
- [link](https://www.fieldtriptoolbox.org/faq/matlab/installation/)
- make `startup.m` in `MATLAB` directory

# the flow of processing 
## pre-processing 
0. read data
1. filtering 
2. ICA 
3. remove noise components 
4. save 

### read data 
- check the header file 

### filtering
- 1-30Hz, bandpass-filter 

### ICA 
- `runica` (EEGLAB)
- display time-strength data (like shown below)
- display 2D topomap of the ratio of components (like shown below) 

![image](https://github.com/user-attachments/assets/d149225c-bbc9-4a69-8675-aedd4e29f4b1)

### remove noise components 
- manually choose components to remove 

### save 
- check the save file name

## divide data
0. read data
1. divide by stimulus

### read data 
- check the file name 

### divide by stimulus 
- fastball
