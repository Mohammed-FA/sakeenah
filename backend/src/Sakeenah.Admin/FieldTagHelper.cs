using Microsoft.AspNetCore.Mvc.Rendering;
using Microsoft.AspNetCore.Mvc.ViewFeatures;
using Microsoft.AspNetCore.Razor.TagHelpers;

namespace Sakeenah.Admin;

/// <summary>Label, control, hint and error of one form field, linked for screen readers.</summary>
[HtmlTargetElement("field", Attributes = "for", TagStructure = TagStructure.WithoutEndTag)]
public class FieldTagHelper(IHtmlGenerator html) : TagHelper
{
    public ModelExpression For { get; set; } = null!;
    /// <summary>text (default), textarea, switch, select, or any input type.</summary>
    public string As { get; set; } = "text";
    public IEnumerable<SelectListItem>? Items { get; set; }
    public string? Empty { get; set; }
    public string? Hint { get; set; }
    public bool Ltr { get; set; }
    public string? Preview { get; set; }
    public string Col { get; set; } = "col-12";
    public string? Autocomplete { get; set; }
    [HtmlAttributeNotBound, ViewContext] public ViewContext View { get; set; } = null!;

    public override void Process(TagHelperContext context, TagHelperOutput o)
    {
        var (name, meta) = (For.Name, For.Metadata);
        var id = View.ViewData.TemplateInfo.GetFullHtmlFieldName(name).Replace('.', '_');
        var max = meta.ValidatorMetadata.OfType<System.ComponentModel.DataAnnotations.StringLengthAttribute>().FirstOrDefault()?.MaximumLength;
        var a = new Dictionary<string, object?> { ["class"] = As switch { "switch" => "form-check-input", "select" => "form-select", _ => "form-control" } };
        if (Hint != null) a["aria-describedby"] = id + "-hint";
        if (Ltr) a["dir"] = "ltr";
        if (Preview != null) a["data-preview"] = Preview;
        if (Autocomplete != null) a["autocomplete"] = Autocomplete;
        if (max != null && As != "switch" && As != "select") a["maxlength"] = max;
        if (meta.ValidatorMetadata.OfType<System.ComponentModel.DataAnnotations.RequiredAttribute>().Any() && As != "switch") a["required"] = "required";
        var format = As switch { "datetime-local" => "{0:yyyy-MM-ddTHH:mm}", "time" => "{0:HH:mm}", _ => null };
        var value = As == "password" ? null : For.Model;
        var control = As switch
        {
            "textarea" => html.GenerateTextArea(View, For.ModelExplorer, name, 4, 0, a),
            "switch" => html.GenerateCheckBox(View, For.ModelExplorer, name, (bool)For.Model, a),
            "select" => html.GenerateSelect(View, For.ModelExplorer, Empty, name, Items, false, a),
            "password" => html.GeneratePassword(View, For.ModelExplorer, name, null, a),
            _ => html.GenerateTextBox(View, For.ModelExplorer, name, value, format, a)
        };
        if (As is "datetime-local" or "time" or "number" or "email") control.Attributes["type"] = As;
        var label = html.GenerateLabel(View, For.ModelExplorer, name, null, new { @class = As == "switch" ? "form-check-label" : "form-label" });

        o.TagName = "div";
        o.TagMode = TagMode.StartTagAndEndTag;
        o.Attributes.SetAttribute("class", Col + (As == "switch" ? " form-check form-switch field-switch" : ""));
        if (As == "switch")
        {
            o.Content.AppendHtml(control).AppendHtml(label);
            o.PostContent.AppendHtml(html.GenerateHiddenForCheckbox(View, For.ModelExplorer, name));
        }
        else o.Content.AppendHtml(label).AppendHtml(control);
        if (Hint != null)
        {
            var hint = new TagBuilder("div");
            hint.AddCssClass("form-text");
            hint.Attributes["id"] = id + "-hint";
            hint.InnerHtml.Append(Hint);
            o.Content.AppendHtml(hint);
        }
        o.Content.AppendHtml(html.GenerateValidationMessage(View, For.ModelExplorer, name, null, "div", new { @class = "text-danger small" }));
    }
}
