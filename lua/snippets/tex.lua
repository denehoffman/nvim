local ls = require("luasnip")
local rep = require("luasnip.extras").rep

local function at_line_start(line)
	return line:match("^%s*%a*$") ~= nil
end

local function parse(trigger, body)
	return ls.parser.parse_snippet({
		trig = trigger,
		condition = at_line_start,
		show_condition = at_line_start,
	}, body)
end

return {
	ls.snippet({
		trig = "begin",
		name = "begin/end environment",
		condition = at_line_start,
		show_condition = at_line_start,
	}, {
		ls.text_node("\\begin{"),
		ls.insert_node(1, "environment"),
		ls.text_node({ "}", "\t" }),
		ls.insert_node(0),
		ls.text_node({ "", "\\end{" }),
		rep(1),
		ls.text_node("}"),
	}),
	parse(
		"eq",
		[[
\begin{equation}
	$0
\end{equation}]]
	),
	parse(
		"align",
		[[
\begin{align}
	$0
\end{align}]]
	),
	parse(
		"items",
		[[
\begin{itemize}
	\item $0
\end{itemize}]]
	),
	parse(
		"enum",
		[[
\begin{enumerate}
	\item $0
\end{enumerate}]]
	),
	parse(
		"center",
		[[
\begin{center}
	$0
\end{center}]]
	),
	parse(
		"figure",
		[[
\begin{figure}[tbp]
	\centering
	$0
	\caption{}
	\label{fig:}
\end{figure}]]
	),
	parse(
		"table",
		[[
\begin{table}[tbp]
	\centering
	\caption{}
	\label{tab:}
	\begin{tabular}{ll}
		\toprule
		$0 \\\\
		\midrule
		 &  \\\\
		\bottomrule
	\end{tabular}
\end{table}]]
	),
	parse(
		"frame",
		[[
\begin{frame}{}
	$0
\end{frame}]]
	),
	parse(
		"columns",
		[[
\begin{columns}[T,onlytextwidth]
	\begin{column}{0.48\textwidth}
		$0
	\end{column}
	\begin{column}{0.48\textwidth}

	\end{column}
\end{columns}]]
	),
}
