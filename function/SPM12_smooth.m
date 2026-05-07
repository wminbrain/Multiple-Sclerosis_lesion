function SPM12_smooth(path,kk)
%-----------------------------------------------------------------------
% Job saved on 13-Sep-2018 10:42:59 by cfg_util (rev $Rev: 6942 $)
% spm SPM - SPM12 (7219)
% cfg_basicio BasicIO - Unknown
% kk: the size of FWHM
%-----------------------------------------------------------------------

close all;
spm('defaults','pet');
spm_jobman('initcfg');

path_all=[path,',1'];

matlabbatch{1}.spm.spatial.smooth.data = {path_all};
matlabbatch{1}.spm.spatial.smooth.fwhm = [kk kk kk];
matlabbatch{1}.spm.spatial.smooth.dtype = 0;
matlabbatch{1}.spm.spatial.smooth.im = 0;
matlabbatch{1}.spm.spatial.smooth.prefix = 's';

spm_jobman('run',matlabbatch);                                                                   
 clear matlabbatch;