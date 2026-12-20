function outDir = Reproduce_Timing
% Repeat the timing protocol in a new folder; timing values vary between runs.
root=fileparts(fileparts(mfilename('fullpath')));
outDir=fullfile(root,'reproduction_runs',['timing_' datestr(now,'yyyymmdd_HHMMSSFFF')]);
assert(~exist(outDir,'dir'),'Output directory already exists.');
mkdir(outDir);
for name={'02_MATLAB','03_Data','05_Figures','06_Verification'}
    mkdir(fullfile(outDir,name{1}));
end
mkdir(fullfile(outDir,'03_Data','inputs'));
mkdir(fullfile(outDir,'03_Data','parameters'));
mkdir(fullfile(outDir,'03_Data','timing'));
copyfile(fullfile(root,'02_MATLAB','timing'),fullfile(outDir,'02_MATLAB','timing'));
copyfile(fullfile(root,'02_MATLAB','embed_figure_fonts.py'),fullfile(outDir,'02_MATLAB','embed_figure_fonts.py'));
copyfile(fullfile(root,'03_Data','inputs','rawdata5G'),fullfile(outDir,'03_Data','inputs','rawdata5G'));
% Use separate MATLAB sessions for the two measurements, as in Sec. IV B.
exe=fullfile(matlabroot,'bin','matlab');
waitOption='';
if ispc
    exe=[exe '.exe'];
    waitOption=' -wait';
end
for name={'Benchmark_Block_Runtime_3Algo_alpha_rawdata','Benchmark_Stream_Runtime_3Algo_alpha_rawdata'}
    cmd=sprintf('"%s"%s -sd "%s" -batch "%s"',exe,waitOption,fullfile(outDir,'02_MATLAB','timing'),name{1});
    status=system(cmd);
    assert(status==0,'Benchmark failed: %s',name{1});
end
% Run the copied helpers from the new directory so the archived data stay intact.
oldDir=pwd;
oldPath=path;
restoreDir=onCleanup(@() cd(oldDir));
restorePath=onCleanup(@() path(oldPath));
cd(fullfile(outDir,'02_MATLAB'));
addpath(fullfile(outDir,'02_MATLAB','timing'));
Redraw_Revision_Figures;
copyfile(fullfile(root,'02_MATLAB','Write_Release_Parameters.m'),fullfile(outDir,'02_MATLAB','Write_Release_Parameters.m'));
Write_Release_Parameters;
fprintf('TIMING_REPRODUCTION_COMPLETE: %s\n',outDir);
fprintf('For embedded-font PDFs, run 02_MATLAB/embed_figure_fonts.py in this new folder.\n');
end
