function test_matlab_jitter_integral()
% Regression for the actual integral-jitter code in the Markdown article.
% Run from the repository root:
%   addpath('tests'); test_matlab_jitter_integral
% Only the numerical integration and returned fields are exercised. Plotting,
% spline fitting and the original measurement CSV are intentionally excluded.

repo = fileparts(fileparts(mfilename('fullpath')));
article = fileread(fullfile(repo, 'AnalogIC', ...
    'Phase Noise and Jitter Characterization in Mixed-Signal Circuits, and the MATLAB Implementation.md'));
start = strfind(article, '%% 5. 计算 Weighted/unweighted integral jitter');
assert(isscalar(start), 'Expected one integral-jitter section');
section = article(start:end);
p = strfind(section, '    if flag_drawFigure');
s = strfind(section, '    % 保存结果');
e = strfind(section, '    % 输出关键结果');
assert(~isempty(p) && ~isempty(s) && ~isempty(e) && p(1)<s(1) && s(1)<e(1));
lines = regexp([section(1:p(1)-1), section(s(1):e(1)-1)], '\r?\n', 'split');
% Bypass only external plot/fit outputs, retaining actual calculations and
% the STC.dataProcessing assignments from the article.
skip = cellfun(@(x) ~isempty(strfind(x, '_fit')) || ...
    ~isempty(strfind(x, 'STC.stc4')), lines);
code = strjoin(lines(~skip), sprintf('\n'));

% Flat, one-sided PSD: integral of each 4*sin^2 weight on [0,f0/2]
% equals twice the unweighted integral for tau=T0, 2*T0 or 4*T0.
f0 = 1e9;
f = linspace(0, f0/2, 10001).';
S = 2e-10 * ones(size(f));
out = run_integral(code, f0, f, S);
assert(isequal(out.f_L_axis, flipud(f)));
assert(isequal(out.f_axis, f));
v0 = S(1)*f0/2;
assert(abs((out.RMS_Jintegral(end)*2*pi*f0)^2 - v0) < 1e-12);
check_weight(out, f, S, f0, '', 1, v0);
check_weight(out, f, S, f0, '2', 2, v0);
check_weight(out, f, S, f0, '4', 4, v0);

% Nonzero lower frequency and descending cutoff pairing.
f0 = 60;
f = [10; 20; 30];
S = 2*ones(size(f));
out = run_integral(code, f0, f, S);
assert(isequal(out.f_L_axis, [30; 20; 10]));
assert(max(abs((out.RMS_Jintegral*2*pi*f0).^2 - [0; 20; 40])) < 1e-12);
assert(max(abs(out.RMS_Jintegral_mUI - out.RMS_Jintegral*f0*1000)) < 1e-12);
disp('PASS: jitter PSD weights (1/2/4-TIE), RMS fields, units and cutoff axis');
end

function out = run_integral(code, f_0, f, S_phi_n)
STC.dataProcessing.f_axis = f;
eval(code);
out = STC.dataProcessing;
end

function check_weight(out, f, S, f0, suffix, n, v0)
psd = out.(['S_phi_n_weighted', suffix]);
rms = out.(['RMS_Jintegral_weighted', suffix]);
mui = out.(['RMS_Jintegral_weighted', suffix, '_mUI']);
expected = S .* abs(1 - exp(-1i*2*pi*f*n/f0)).^2;
assert(all(psd >= 0) && max(abs(psd - expected)) < 1e-20);
assert(psd(1) == 0);
assert(rms(1) == 0 && all(diff(rms) >= -1e-24));
assert(abs((rms(end)*2*pi*f0)^2 - 2*v0) < 1e-12);
assert(max(abs(mui - rms*f0*1000)) < 1e-12);
end
