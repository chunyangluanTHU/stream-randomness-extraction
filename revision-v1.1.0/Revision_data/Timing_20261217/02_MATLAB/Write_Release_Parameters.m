function Write_Release_Parameters
root=fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(root,'02_MATLAB','timing'));
if ~exist(fullfile(root,'03_Data','parameters'),'dir')
    mkdir(fullfile(root,'03_Data','parameters'));
end
records=repmat(revision_parameters(1280,0.5,1),0,1);
for nRaw=sort([2.^(9:21),1250158,1280])
    for alpha=[0.5 0.8]
        for alg=1:3
            records(end+1)=revision_parameters(nRaw,alpha,alg); %#ok<AGROW>
        end
    end
end
writetable(struct2table(records),fullfile(root,'03_Data','parameters','All_Dimensions_Parameters.csv'));
save(fullfile(root,'03_Data','parameters','All_Dimensions_Parameters.mat'),'records');
assert(numel(records)==90);
end
