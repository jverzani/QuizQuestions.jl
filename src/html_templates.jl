## Could tidy up this HTML to make it look nicer
html_templates = Dict()

# code to support scorecard widget
scorecard_correct_partial = """
  const correct_answer   = new CustomEvent("quizquestion_answer",
          {bubbles:true, detail:{correct: 1}}
  );
  this.dispatchEvent(correct_answer);
"""

scorecard_incorrect_partial = """
  const incorrect_answer = new CustomEvent("quizquestion_answer",
           {bubbles:true, detail:{correct: 0}}
  );
  this.dispatchEvent(incorrect_answer);
"""

# feedback is written into a live region (role="status") so it is announced
# by screen readers; decorative symbols are hidden from assistive technology.
# The region is cleared first, then filled, so repeated identical messages
# (e.g. "Incorrect" twice) are announced again.
grading_partial = """
  var explanation = document.getElementById("explanation_{{:ID}}");
  var msgHTML;
  if(correct) {
    msgHTML = "<div class='pluto-output admonition note alert alert-success'><span><span aria-hidden='true'>✔&nbsp;</span>{{#:CORRECT}}{{{:CORRECT}}}{{/:CORRECT}}{{^:CORRECT}}Correct{{/:CORRECT}}</span></div>";
    if (explanation != null) {
       explanation.style.display = "none";
    }
    $(scorecard_correct_partial)
  } else {
    msgHTML = "<div class='pluto-output admonition alert alert-danger'><span><span aria-hidden='true'>✗&nbsp;</span>{{#:INCORRECT}}{{{:INCORRECT}}}{{/:INCORRECT}}{{^:INCORRECT}}Incorrect{{/:INCORRECT}}" +
      (explanation != null ? "<span class='qq-visually-hidden'>. An explanation is shown below.</span>" : "") +
      "</span></div>";
    if (explanation != null) {
       explanation.style.display = "block";
    }
    $(scorecard_incorrect_partial)
  }
  msgBox.innerHTML = "";
  setTimeout(function() { msgBox.innerHTML = msgHTML; }, 50);
"""

## Basic question
## has label and hint option.
## Hint is put with label when present; otherwise, it appears at bottom of form.
## this is overridden with input widget in how show method is called
## The label is given the id `qlabel_ID` so that the form controls can
## reference it with `aria-labelledby`.
html_templates["question_tpl"] = mt"""
<style>
.qqquestion .qq-visually-hidden {
  position: absolute !important; width: 1px !important; height: 1px !important;
  padding: 0 !important; margin: -1px !important; overflow: hidden !important;
  clip: rect(0,0,0,0) !important; white-space: nowrap !important; border: 0 !important;
}
.qqquestion :focus-visible { outline: 3px solid #1A5FB4; outline-offset: 2px; }
.qqquestion [aria-disabled="true"] { cursor: default; }
</style>
<script>
var ID = "{{:ID}}"
</script>
<form class="mx-2 my-3 mw-100 qqquestion"
      name='WeaveQuestion'
      data-id='{{:ID}}'
      data-controltype='{{:TYPE}}'
      onSubmit='return false;'
      >
  <div class='form-group {{:STATUS}}'>
    <div class='controls'>
      <div class="form" id="controls_{{:ID}}" correct='-1' attempts='0'>
        {{#:LABEL}}
        <div class="qqlabel"><span id="qlabel_{{:ID}}">{{{:LABEL}}}</span>{{#:HINT}}<span class="qqhint" title="{{:HINT}}"><span aria-hidden="true">&nbsp;🎁</span><span class="qq-visually-hidden">Hint: {{:HINT}}</span></span>{{/:HINT}}</div>
        {{/:LABEL}}
        <div style="padding-top: 5px">
        {{{:FORM}}}
        {{^:LABEL}}
        {{#:HINT}}<span class="qqhint" title="{{:HINT}}"><span aria-hidden="true">&nbsp;🎁</span><span class="qq-visually-hidden">Hint: {{:HINT}}</span></span>{{/:HINT}}
        {{/:LABEL}}
        </div>
      </div>
    </div>
    <div id='{{:ID}}_message'
         class='qqmessage'
         role='status'
         style="padding-bottom: 15px"></div>
    {{#:EXPLANATION}}
    <div id="explanation_{{:ID}}"
         class='pluto-output admonition alert alert-danger qqexplanation'
         style="display:none;background-color:{{:EXPLANATION_BG}};">
    {{{:EXPLANATION}}}
    </div>
    {{/:EXPLANATION}}
  </div>
</form>
<script>
document.getElementById('controls_{{:ID}}').addEventListener("quizquestion_answer", (e) => {
	      var o = document.getElementById('controls_{{:ID}}')
	      var atts = Number(o.getAttribute("attempts"))
	      o.setAttribute("correct",  e.detail.correct);
	      o.setAttribute("attempts", atts + 1)
	  }, true)
</script>

<script text='text/javascript'>
{{{:GRADING_SCRIPT}}
</script>
"""

html_templates["input_grading_script"] = jmt"""
document.getElementById("{{:ID}}").addEventListener("change", function() {
  var correct = {{{:CORRECT_ANSWER}}};
  var msgBox = document.getElementById('{{:ID}}_message');
  $(grading_partial)
});
"""

##
html_templates["function_grading_script"] = jmt"""
document.getElementById("{{:ID}}").addEventListener("change", function() {
  var correct = ({{{:FUNCTION}}})(this.value);
  var msgBox = document.getElementById('{{:ID}}_message');
  $(grading_partial)
});
"""

##
## the input is named by the question's label when there is one
## (`LABELLEDBY`), otherwise by its placeholder text.
html_templates["inputq_form"] = mt"""
</br>
<div class="input-group">
    <input id="{{:ID}}"
           type="{{:TYPE}}"
           {{#:STEP}}step="{{:STEP}}"{{/:STEP}}
           class="form-control qqinput"
           placeholder="{{:PLACEHOLDER}}"
           {{#:LABELLEDBY}}aria-labelledby="{{:LABELLEDBY}}"{{/:LABELLEDBY}}{{^:LABELLEDBY}}aria-label="{{:PLACEHOLDER}}"{{/:LABELLEDBY}}
           {{#:UNITS}}aria-describedby="units_{{:ID}}"{{/:UNITS}}>
    {{#:UNITS}}
    <span class="input-group-append" id="units_{{:ID}}">&nbsp;{{{:UNITS}}}&nbsp;</span>
    {{/:UNITS}}
    {{#:HINT}}
    <span class="input-group-append qqhint" title="{{:HINT}}"><span aria-hidden="true">&nbsp;🎁</span><span class="qq-visually-hidden">Hint: {{:HINT}}</span></span>
    {{/:HINT}}
</div>
"""

## when a question has no label, the group gets a generic accessible name
_group_name(LABELLEDBY, fallback) = isempty(LABELLEDBY) ?
    "aria-label=\"$fallback\"" : "aria-labelledby=\"$LABELLEDBY\""


## Multiple choice (one of many)
## XXX add {{INLINE}}
## We do *not* use sibling elements, as suggested by Bootstrap here
html_templates["Radioq"] = mt"""
<fieldset role="radiogroup" {{{:GROUPNAME}}} style="border:0px">
{{#:ITEMS}}
<div class="form-check">
    <label class="form-check-label qqradio"
           for="radio_{{:ID}}_{{:VALUE}}">
    <input class="form-check-input"
           type="radio"
           name="radio_{{:ID}}"
           id="radio_{{:ID}}_{{:VALUE}}"
           value="{{:VALUE}}">
    <span class="label-body px-1">
        {{{:LABEL}}}
    </span>
    </label>
</div>
{{/:ITEMS}}
</fieldset>
"""

html_templates["radio_grading_script"] = """
document.querySelectorAll('input[name="radio_{{:ID}}"]').forEach(function(rb) {
rb.addEventListener("change", function() {
    var correct = rb.value == {{:CORRECT_ANSWER}};
    var msgBox = document.getElementById('{{:ID}}_message');
    $(grading_partial)
})});
"""
## ----
## After a choice, the buttons are marked with aria-disabled (not disabled),
## so focus stays on the chosen button. The result is written to the live
## region; the symbols have text equivalents for screen readers.
html_templates["Buttonq"] = jmt"""
<div id="buttongroup_{{:ID}}"
     role="group" {{{:GROUPNAME}}}
     class="btn-group-vertical w-100">
  {{#:BUTTONS}}
  <button type="button"
          class="btn toggle-btn px-4 my-1 btn-light btn-block active qqbutton"
          aria-pressed="false"
          id="button_{{:ID}}_{{:i}}"
          value="{{:ANSWER}}"
          style="width:100%;text-align:left; padding-left:10px; {{#:BLUE}}background:{{{:BLUE}}}{{/:BLUE}}"
          onclick="return false;">
    {{{:TEXT}}
  </button>
  {{/:BUTTONS}}
</div>
<script>
(function() {
  var answered = false;
  var buttons = document.querySelectorAll('[id^="button_{{:ID}}_"]');
  buttons.forEach(function(choice) {
    choice.addEventListener("click", function() {
	if (answered) { return; }
	answered = true;
	var correct = this.value == "correct";
	var explanation = document.getElementById("explanation_{{:ID}}");
	this.setAttribute("aria-pressed", "true");

	if (!correct) {
            $(scorecard_incorrect_partial)
	    {{#:RED}}this.style.background = "{{{:RED}}}";{{/:RED}}
	    var text = this.innerHTML;
	    this.innerHTML = "<em aria-hidden='true'>{{{:INCORRECT}}</em><span class='qq-visually-hidden'>Incorrect choice: </span>&nbsp;" + text ;
            if (explanation != null) {
               explanation.style.display = "block";
            }
	} else {
          $(scorecard_correct_partial)
        }
	buttons.forEach(function(btn) {
	    btn.setAttribute("aria-disabled", "true");
	    if (btn.value == "correct") {
                {{#:GREEN}}btn.style.background = "{{{:GREEN}}}";{{/:GREEN}}
		var text = btn.innerHTML;
		btn.innerHTML =  " <em aria-hidden='true'>{{{:CORRECT}}}</em><span class='qq-visually-hidden'>Correct answer: </span>&nbsp;" + text ;
		btn.style.fontSize = "1.1rem";
		btn.style.color = "black";
                btn.style.borderRadius = "12px";
	    }
	});
	var msg = correct ? "Correct." :
	    "Incorrect. The correct answer is now marked with a check." +
	    (explanation != null ? " An explanation is shown below." : "");
	var msgBox = document.getElementById("{{:ID}}_message");
	msgBox.innerHTML = "";
	setTimeout(function() {
	    msgBox.innerHTML = "<span class='qq-visually-hidden'>" + msg + "</span>";
	}, 50);
    });
  });
})();
</script>
"""



html_templates["Multiq"] = mt"""
<div role="group" {{{:GROUPNAME}}}>
{{#:ITEMS}}
<div class="form-check">
  <label>
    <input class="form-check-input qqmulti"
           type="checkbox"
           name="check_{{:ID}}"
           id="check_{{:ID}}_{{:VALUE}}"
           value="{{:VALUE}}">
      <span class="label-body">
        {{{:LABEL}}}
      </span>
  </label>
</div>
{{/:ITEMS}}
</div>
"""

html_templates["multi_grading_script"] = """
document.querySelectorAll('input[name="check_{{:ID}}"]').forEach(function(rb) {
rb.addEventListener("change", function() {
    var choice_buttons = document.getElementsByName("check_{{:ID}}");
    var selected = [];
    for (var i=0; i < choice_buttons.length; i++) {
        if (choice_buttons[i].checked) {
           selected.push(i+1)
        }
    }
    var a = selected;
    var b = {{{:CORRECT_ANSWER}}};
    // https://stackoverflow.com/questions/7837456/how-to-compare-arrays-in-javascript
    var correct =  (a.length === b.length && a.find((v,i) => v !== b[i]) === undefined)
    var msgBox = document.getElementById('{{:ID}}_message');
    $(grading_partial)
})});
"""

html_templates["MultiButtonq"] = mt"""
<div id="buttongroup_{{:ID}}"
     role="group" {{{:GROUPNAME}}}
     class="btn-group-vertical w-100">
  {{#:BUTTONS}}
  <button type="button"
          class="btn toggle-btn px-4 my-1  btn-light btn-block active qqmultibutton"
          aria-pressed="false"
          id="button_{{:ID}}_{{:i}}"
          name="{{:i}}"
          value="unclicked"
          style="width:100%;text-align:left; padding-left:10px; {{#:BLUE}}background:{{{:BLUE}}}{{/:BLUE}}"
          onclick="return false;">
       {{{:TEXT}}
  </button>
  {{/:BUTTONS}}
  <div class="col mt-1 align-self-center">
  <button type="button"
          id="button_{{:ID}}-done"
          class="btn btn-primary"
          style="display:block; margin:auto;text-align:center;{{#:BLUE}}background:{{{:BLUE}}}{{/:BLUE}}"
          onclick="return false;">
      DONE
  </button>
  </div>
</div>

"""

html_templates["multi_button_grading_script"] = """
(function() {
var graded = false;
// toggle button select
document.querySelectorAll('[id^="button_{{:ID}}_"]').forEach(function(btn) {
    btn.addEventListener("click", function(btn) {
	if (graded) { return; }
	var unclicked = (this.value == "unclicked")
	if (unclicked) {
            this.style.background = "{{{:SELECTED_COLOR}}}";
	    this.value = "clicked";
            this.setAttribute("aria-pressed", "true");
	} else {
	    this.style.background = null;
	    this.value="unclicked";
            this.setAttribute("aria-pressed", "false");
	}
    });
})

// grade question
document.querySelector('[id^="button_{{:ID}}-done"]').addEventListener("click", function() {
    if (graded) { return; }
    graded = true;
    this.setAttribute("aria-disabled", "true");
    var multi_choice_buttons = document.querySelectorAll('[id^="button_{{:ID}}_"]');
    var selected = [];
    var correct = {{{:CORRECT_ANSWER}}};
    for (var i=0; i < multi_choice_buttons.length; i++) {
	var btn = multi_choice_buttons[i];
        btn.setAttribute("aria-disabled", "true");
	var btn_txt = btn.innerHTML;
	if (multi_choice_buttons[i].value == "clicked") {
	    selected.push(i+1)
	}
	if (correct.indexOf(i+1) < 0) {
	    btn.innerHTML = "{{{:INCORRECT_flag}}}" + btn_txt
	} else {
	    btn.innerHTML =  "{{{:CORRECT_flag}}}" + btn_txt
            btn.style.fontSize = "1.1rem";
            btn.style.borderRadius = "12px";
        }
      }
      var a = selected;
      var b = {{{:CORRECT_ANSWER}}}
          // https://stackoverflow.com/questions/7837456/how-to-compare-arrays-in-javascript
      var  correct =  (a.length === b.length && a.find((v,i) => v !== b[i]) === undefined)
      var msgBox = document.getElementById('{{:ID}}_message');
      $(grading_partial)
})
})();
"""

## ----
## each select is named by the question text beside it
html_templates["Matchq"] = mt"""
<div role="group" {{{:GROUPNAME}}} style="display: grid;grid-template-columns: 1fr 5fr">
{{#:ITEMS}}

<div>
  <select name="select_{{:ID}}"
          id="select_{{:ID}}_{{:NO}}"
          aria-labelledby="matchq_{{:ID}}_{{:NO}}">
     <option value=0 selected="selected">{{{:BLANK}}}</option>
     {{#:ANSWER_CHOICES}}
     <option value="{{:INDEX}}">{{{:LABEL}}}</option>
     {{/:ANSWER_CHOICES}}
  </select>
</div>
<div id="matchq_{{:ID}}_{{:NO}}">{{{:QUESTION}}}</div>

{{/:ITEMS}}
</div>

"""

html_templates["matchq_grading_script"] = """
      function callback(element, iterator) {
	  element.addEventListener("change", function() {
	      var a = [];
	      var selectors = document.querySelectorAll('[id ^= "select_{{:ID}}"]');
	      Array.prototype.forEach.call(selectors, function (element, iterator) {
		 a.push(element.value);
	      })
              var b = {{{:CORRECT_ANSWER}}};
              // https://stackoverflow.com/questions/7837456/how-to-compare-arrays-in-javascript
              var correct =  (a.length === b.length && a.find((v,i) => v !== b[i]) === undefined)
              var msgBox = document.getElementById('{{:ID}}_message');
              $(grading_partial)
	  })
      }
      Array.prototype.forEach.call(document.querySelectorAll('[id ^= "select_{{:ID}}"]'), callback);
"""


## ----

html_templates["fill_in_blank_select"] = """
  <select name="select_{{:ID}}"
          id="select_{{:ID}}">
     <option value="0"
             selected="selected">{{{:BLANK}}}</option>
     {{#:ANSWER_CHOICES}}
     <option value="{{:INDEX}}">{{{:LABEL}}}</option>
    {{/:ANSWER_CHOICES}}
  </select>
<label for="select_{{:ID}}"
       class="qq-visually-hidden">Make a selection</label>
"""

html_templates["fill_in_blank_input"] = """
<input id="{{:ID}}"
       type="{{:TYPE}}"
       class="form-{{^:INLINE}}control{{/:INLINE}} qqfillinblank"
       placeholder="{{:PLACEHOLDER}}">
<label for="{{:ID}}"
       class="qq-visually-hidden">Fill in the blank</label>
"""


## -------
## The image takes alt text from the author. Clicking works with a mouse;
## the radio group of regions is the keyboard (and screen reader)
## alternative: choosing a region grades its center point.
html_templates["hotspot"] = """
<div class="qqhotspot">
<img id="hotspot_{{{:ID}}}"
     alt="{{:ALT}}"
     style="cursor: crosshair"
     src="data:image/gif;base64,{{{:IMG}}}" />
<fieldset role="radiogroup"
          aria-labelledby="hotspot_legend_{{:ID}}"
          style="border:0; padding:0; margin: 0.5em 0 0 0;">
  <legend id="hotspot_legend_{{:ID}}"
          style="font-size: 1rem; float: none; width: auto; margin: 0;">Or choose a region of the image:</legend>
  {{#:REGIONS}}
  <div class="form-check form-check-inline">
    <input class="form-check-input"
           type="radio"
           name="hotspot_region_{{:ID}}"
           id="hotspot_region_{{:ID}}_{{:NO}}"
           data-x="{{:X}}" data-y="{{:Y}}">
    <label class="form-check-label"
           for="hotspot_region_{{:ID}}_{{:NO}}">{{{:NAME}}}</label>
  </div>
  {{/:REGIONS}}
</fieldset>
</div>
"""

html_templates["hotspot_grading_script"] = """
(function() {
  var grade = function(x, y) {
      var correct = {{{:CORRECT_ANSWER}}}
      var msgBox = document.getElementById('{{:ID}}_message');
      $(grading_partial)
  };

  document.getElementById("hotspot_{{{:ID}}}").addEventListener("click", function(e) {
      var u = e.offsetX;
      var v = e.offsetY;
      var w = this.offsetWidth;
      var h = this.offsetHeight

      var x = u/w;
      var y = (h-v)/h

      grade.call(this, x, y);
  });

  document.querySelectorAll('input[name="hotspot_region_{{:ID}}"]').forEach(function(rb) {
      rb.addEventListener("change", function() {
          grade.call(this, Number(this.dataset.x), Number(this.dataset.y));
      });
  });
})();
"""

## -----
## Clicking a point needs a mouse; the "x value" input is the keyboard
## alternative: it grades the point of the first trace nearest that x.
html_templates["plotlylight_xinput"] = """
<div class="qqplotinput" style="margin-top: 0.5em">
  <label for="xinput_{{:ID}}">Or enter an x value:</label>
  <input id="xinput_{{:ID}}"
         type="number"
         step="any"
         class="form-control qqinput"
         style="display: inline-block; max-width: 12em;"
         aria-describedby="xinput_point_{{:ID}}">
  <span id="xinput_point_{{:ID}}"></span>
</div>
"""

html_templates["plotlylight_grading_script"] = """
(function() {
  var gd = document.getElementById("{{{:ID}}}");
  var grade = function(x, y) {
      var correct = {{{:CORRECT_ANSWER}}}
      var msgBox = document.getElementById('{{:ID}}_message');
      $(grading_partial)
  };

  document.getElementById("xinput_{{:ID}}").addEventListener("change", function() {
      var x0 = parseFloat(this.value);
      if (isNaN(x0) || !gd.data || gd.data.length == 0) { return; }
      var tr = gd.data[0];
      var i = 0;
      for (var j = 1; j < tr.x.length; j++) {
          if (Math.abs(tr.x[j] - x0) < Math.abs(tr.x[i] - x0)) { i = j; }
      }
      var x = tr.x[i], y = tr.y[i];
      document.getElementById("xinput_point_{{:ID}}").textContent =
          " Nearest point on the graph: (" + Number(x).toPrecision(4) + ", " + Number(y).toPrecision(4) + ")";
      grade.call(this, x, y);
  });

  gd.on("plotly_click", function(e) {
      grade.call(gd, e.points[0].x, e.points[0].y);
  });
})();
"""


## ------
## keep scorecard by reading values in each form control box.
html_templates["scorecard_tpl"] = """
<div id="scorecard"></div>
<script>
//      const correct_answer   = new CustomEvent("quizquestion_answer", {bubbles:true, detail:{correct: 1}});
//      const incorrect_answer = new CustomEvent("quizquestion_answer", {bubbles:true, detail:{correct: 0}});
      window.addEventListener("quizquestion_answer",
        (e) => {
            // compute values for each here!
            var score = []; // array of arrays
            var n = 0;
            var n_correct = 0;
            var n_attempted = 0;
            var n_attempts = 0;

            document.querySelectorAll('[id^="controls_"]').forEach(function(o) {
                var correct = Number(o.getAttribute("correct"));
                var attempts = Number(o.getAttribute("attempts"));
                var attempted = 0
                n++
                if (correct == 1) {
                  n_correct++
                  n_attempted++
                  attempted = 1
                } else if (correct == 0) {
                  n_attempted++
                  attempted = 1
                } else {
                  // no attempt
                }
                n_attempts += attempts
               	score.push([correct, attempts, attempted]);
            });

        // debug
        console.log("attempted", n_attempted, "total attempts", n_attempts, "correct", n_correct, "questions", n);

        var completed = (n_attempted == n);
        {{#:ONCOMPLETION}}if (completed) { {{/:ONCOMPLETION}}

	var percent_correct = (n_correct / n) * 100;
        var percent_attempted = (n_attempted / n) * 100;

	{{{:MESSAGE}}}

	txt = txt.replace("{{:attempted}}", n_attempted);
	txt = txt.replace("{{:total_attempts}}", n_attempts)    ;
	txt = txt.replace("{{:correct}}", n_correct);
	txt = txt.replace("{{:total_questions}}", n);
        {{#:ONCOMPLETION}}
        } else {
	    // not completed
	    txt = "{{:NOT_COMPLETED_MSG}}";
        }
        {{/:ONCOMPLETION}}

        var el = document.getElementById("scorecard")
        if (el !== null && txt.length > 0) {
	    el.innerHTML = txt;
        }

    }, false);

</script>
"""
