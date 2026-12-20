using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Sakeenah.Application;

namespace Sakeenah.Admin.Controllers;

public abstract class PanelController : Controller
{
    protected const int PageSize = 20;
    protected CancellationToken Ct => HttpContext.RequestAborted;

    protected void Done(string text) => TempData["ok"] = text;

    /// <summary>Runs a button's action and returns to the list, with the outcome shown there.</summary>
    protected async Task<IActionResult> Act(Func<Task> work, string ok, string back = "Index")
    {
        try
        {
            await work();
            Done(ok);
        }
        catch (Exception e) when (Explain(e) is { } text)
        {
            TempData["error"] = text;
        }
        return RedirectToAction(back);
    }

    /// <summary>Saves a form. False leaves the reason in ModelState, and the typed values on screen.</summary>
    protected async Task<bool> Save(Func<Task> work, string ok)
    {
        if (!ModelState.IsValid) return false;
        try
        {
            await work();
            Done(ok);
            return true;
        }
        catch (Exception e) when (Explain(e) is { } text)
        {
            ModelState.AddModelError((e as RuleException)?.Field ?? "", text);
            return false;
        }
    }

    private static string? Explain(Exception e) => e switch
    {
        RuleException or NotFoundException => e.Message,
        DbUpdateConcurrencyException => "عدّل شخص آخر هذا العنصر أثناء تحريرك له. أعد فتح الصفحة لترى النسخة الأحدث.",
        _ => null
    };

    protected static (int Skip, int Page) Paging(int page) => ((Math.Clamp(page, 1, 100_000) - 1) * PageSize, Math.Clamp(page, 1, 100_000));
    protected void SetPages(int page, int total) => ViewData["Pages"] = new PageInfo(page, (total + PageSize - 1) / PageSize, total);
}
