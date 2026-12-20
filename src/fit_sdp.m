function [labels, ok, status, Z] = fit_sdp(X,K,seed)
%FIT_SDP Solve the full-Gram relaxation and round its rows.
% A finite but numerically rejected solution never receives a score.
A = X'*X;
A = (A+A')/2;
check_settings();
transcript = evalc('[Z,status,tolerance] = optimize(A,K);');
check_settings();
ok = isequal(size(Z),[size(X,2) size(X,2)]) && ...
    accept_sdp(Z,K,status,tolerance,transcript);
labels = [];
if ~isempty(Z) && isreal(Z) && all(isfinite(Z(:)))
    [candidate,complete] = round_rows(Z,K,seed);
    ok = ok && complete;
    if ok, labels = candidate; end
else
    ok = false;
end
end

function [Z,status,tolerance] = optimize(A,K)
n = size(A,1);
cvx_begin sdp
    cvx_solver SDPT3
    cvx_precision default
    variable Z(n,n) symmetric
    maximize(sum(sum(A .* Z)))
    subject to
        Z >= 0;                  % Positive semidefinite in CVX SDP mode
        Z(:) >= 0;               % Entrywise nonnegativity
        Z*ones(n,1) == ones(n,1);
        trace(Z) == K;
cvx_end
status = cvx_status;
tolerance = NaN;
if exist('cvx_slvtol','var'), tolerance = cvx_slvtol; end
end

function check_settings()
% CVX also prints the settings when the return value is requested.
[~,custom] = evalc('cvx_solver_settings()');
assert(isempty(custom) || (isstruct(custom) && isempty(fieldnames(custom))), ...
    'Remove custom SDPT3 settings before running the experiments.');
assert(isequal(cvx_precision,[eps^0.5 eps^0.5 eps^0.25]), ...
    'The experiments require default CVX precision.');
end
