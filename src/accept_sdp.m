function accepted = accept_sdp(Z,K,status,tolerance,transcript)
%ACCEPT_SDP Check the raw optimizer and the final CVX and SDPT3 summaries.
% Caller selects SDPT3 4.0 at default CVX precision with no custom settings.
accepted = false;
if ~strcmp(status,'Solved') || ~isreal(tolerance) || ~isscalar(tolerance) || ...
        ~isfinite(tolerance) || tolerance < 0 || tolerance > sqrt(eps)
    return
end
n = size(Z,1);
if ~isreal(Z) || ~isequal(size(Z),[n n]) || n==0 || any(~isfinite(Z(:)))
    return
end
% Symmetrization is only for the eigenvalue check, never for rounding.
if norm(Z*ones(n,1)-ones(n,1),Inf)>1e-6 || abs(trace(Z)-K)>1e-6 || ...
        norm(Z-Z','fro')>1e-8 || min(Z(:)) < -1e-6 || ...
        min(eig(full((Z+Z')/2))) < -1e-6
    return
end
text = regexprep(transcript,'\r\n?','\n');
if isempty(regexp(text,'(?m)^[ \t]*Calling[ \t]+SDPT3[ \t]+4\.0:', 'once')), return; end
starts = regexp(text,'(?m)^[ \t]*number[ \t]+of[ \t]+iterations[ \t]*=');
if isempty(starts), return; end
tail = text(starts(end):end);
reported = regexp(tail,'(?m)^[ \t]*Status:[ \t]*([^\n]+)$','tokens');
if isempty(reported) || ~strcmp(strtrim(reported{end}{1}),status), return; end

% SDPT3 repeats the previous scaled/unscaled qualifier with ditto marks.
values = nan(1,3);
scaled = false;
for line = splitlines(string(tail))'
    s = char(strtrim(line));
    if startsWith(s,'---'), break; end
    token = regexp(s,'^([^=]+)=\s*(\S+)$','tokens','once');
    if isempty(token), continue; end
    field = strtrim(regexprep(token{1},'\s+',' '));
    value = str2double(regexprep(token{2},'[dD]','e'));
    if strcmp(field,'relative gap')
        values(1) = value;
    elseif startsWith(field,'rel. primal infeas')
        scaled = contains(field,'(scaled problem)');
        if scaled, values(2) = value; end
    elseif startsWith(field,'rel. dual') && (contains(field,'(scaled problem)') || ...
            (scaled && contains(field,'"') && ~contains(field,'(unscaled problem)')))
        values(3) = value;
    end
end
accepted = isreal(values) && all(isfinite(values));
end
