function plan = buildfile
import matlab.buildtool.tasks.*

plan = buildplan(localfunctions);

plan("clean") = CleanTask;
plan("check") = CodeIssuesTask;

proj = plan.Project;
testFiles = proj.findFiles("Label","Test");
plan("test") = TestTask(testFiles);

plan.DefaultTasks = ["check" "test"];
end
