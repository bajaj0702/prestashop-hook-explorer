<div class="panel">
    <h3>
        <i class="icon-random"></i>
        KDP Hook Explorer
    </h3>

    <p>
        Explore PrestaShop hooks and quickly see which modules are attached to each hook.
    </p>
</div>

<div class="row">
    <div class="col-lg-4">
        <div class="panel text-center">
            <h2>{$summary.total_hooks}</h2>
            <p>Total Hooks</p>
        </div>
    </div>

    <div class="col-lg-4">
        <div class="panel text-center">
            <h2>{$summary.total_attached_modules}</h2>
            <p>Attached Modules</p>
        </div>
    </div>

    <div class="col-lg-4">
        <div class="panel text-center">
            <h2>{$summary.empty_hooks}</h2>
            <p>Empty Hooks</p>
        </div>
    </div>
</div>

<div class="panel">
    <form method="get" class="form-inline">
        <input type="hidden" name="controller" value="AdminKdpHookExplorer">
        <input type="hidden" name="token" value="{$token|escape:'html':'UTF-8'}">

        <label>Hook:</label>
        <input type="text"
               name="hook"
               value="{$hook_search|escape:'html':'UTF-8'}"
               class="form-control"
               placeholder="displayHeader">

        <label style="margin-left:10px;">Module:</label>
        <input type="text"
               name="module_name"
               value="{$module_search|escape:'html':'UTF-8'}"
               class="form-control"
               placeholder="ps_facetedsearch">

        <label style="margin-left:10px;">Filter:</label>
        <select name="status_filter" class="form-control">
            <option value="all" {if $status_filter == 'all'}selected{/if}>All Hooks</option>
            <option value="empty" {if $status_filter == 'empty'}selected{/if}>Empty Hooks</option>
            <option value="inactive" {if $status_filter == 'inactive'}selected{/if}>Hooks With Inactive Modules</option>
        </select>

        <button type="submit" class="btn btn-primary">
            <i class="icon-search"></i>
            Search
        </button>

        <a href="{$current_url|escape:'html':'UTF-8'}" class="btn btn-default">
            Reset
        </a>

        <a href="{$current_url|escape:'html':'UTF-8'}&export=csv&hook={$hook_search|escape:'html':'UTF-8'}&module_name={$module_search|escape:'html':'UTF-8'}&status_filter={$status_filter|escape:'html':'UTF-8'}"
           class="btn btn-success">
            <i class="icon-download"></i>
            Export CSV
        </a>
    </form>
</div>

<div class="panel">
    <h3>
        Hook Attachments
    </h3>

    <div style="overflow-x:auto;">
        <table class="table table-bordered table-striped">
            <thead>
                <tr>
                    <th style="width:60px;">ID</th>
                    <th>Hook</th>
                    <th>Title / Description</th>
                    <th style="width:140px;">Modules</th>
                    <th style="width:130px;">Details</th>
                </tr>
            </thead>

            <tbody>
                {foreach from=$hooks item=hook}
                    <tr>
                        <td>{$hook.id_hook}</td>

                        <td>
                            <strong>
                                {$hook.hook_name|escape:'html':'UTF-8'}
                            </strong>
                        </td>

                        <td>
                            {if $hook.hook_title}
                                <strong>{$hook.hook_title|escape:'html':'UTF-8'}</strong>
                            {else}
                                <span class="text-muted">No title</span>
                            {/if}

                            {if $hook.hook_description}
                                <br>
                                <small>{$hook.hook_description|escape:'html':'UTF-8'}</small>
                            {/if}
                        </td>

                        <td>
                            {if $hook.module_count == 0}
                                <span class="badge badge-warning">0</span>
                            {elseif $hook.module_count <= 5}
                                <span class="badge badge-success">{$hook.module_count}</span>
                            {elseif $hook.module_count <= 15}
                                <span class="badge badge-info">{$hook.module_count}</span>
                            {else}
                                <span class="badge badge-danger">{$hook.module_count}</span>
                            {/if}
                        </td>

                        <td>
                            {if $hook.module_count > 0}
                                <button type="button"
                                        class="btn btn-primary btn-sm hook-details-btn"
                                        data-hook-id="{$hook.id_hook}">
                                    <i class="icon-eye"></i>
                                    View
                                </button>
                            {else}
                                <span class="text-muted">No modules</span>
                            {/if}
                        </td>
                    </tr>
                {/foreach}
            </tbody>
        </table>
    </div>
</div>

{foreach from=$hooks item=hook}
    {if $hook.module_count > 0}
        <div id="hook-data-{$hook.id_hook}" style="display:none;">

            <h4 style="margin-top:0;">
                {$hook.hook_name|escape:'html':'UTF-8'}
            </h4>

            {if $hook.hook_title}
                <p>
                    <strong>Title:</strong>
                    {$hook.hook_title|escape:'html':'UTF-8'}
                </p>
            {/if}

            <table class="table table-bordered table-striped">
                <thead>
                    <tr>
                        <th style="width:120px;">Position</th>
                        <th>Module</th>
                        <th style="width:120px;">Status</th>
                    </tr>
                </thead>

                <tbody>
                    {foreach from=$hook.modules item=module}
                        <tr>
                            <td>{$module.position}</td>

                            <td>
                                <code>{$module.module_name|escape:'html':'UTF-8'}</code>
                            </td>

                            <td>
                                {if $module.module_active}
                                    <span class="badge badge-success">Active</span>
                                {else}
                                    <span class="badge badge-danger">Inactive</span>
                                {/if}
                            </td>
                        </tr>
                    {/foreach}
                </tbody>
            </table>

        </div>
    {/if}
{/foreach}

<div class="modal fade" id="hookModulesModal" tabindex="-1">
    <div class="modal-dialog modal-lg">
        <div class="modal-content">

            <div class="modal-header">
                <button type="button" class="close" data-dismiss="modal">
                    &times;
                </button>

                <h4 class="modal-title">
                    Hook Modules
                </h4>
            </div>

            <div class="modal-body" id="hookModulesContent">
                Loading...
            </div>

            <div class="modal-footer">
                <button type="button" class="btn btn-default" data-dismiss="modal">
                    Close
                </button>
            </div>

        </div>
    </div>
</div>

<div class="panel" style="
    background: linear-gradient(135deg,#0d6efd,#0b5ed7);
    color:#fff;
    border:none;
    border-radius:12px;
">
    <div class="row">
        <div class="col-lg-8">
            <h2 style="margin-top:0;color:#fff;">
                Need help debugging PrestaShop hooks?
            </h2>

            <p style="font-size:15px;opacity:.95;">
                KDP Infusion helps with PrestaShop module development, hook debugging,
                theme customization, performance optimization, and eCommerce development.
            </p>
        </div>

        <div class="col-lg-4 text-center">
            <a href="https://kdpinfusion.com/"
               target="_blank"
               class="btn btn-default btn-lg"
               style="font-weight:600;">
                Contact KDP Infusion →
            </a>
        </div>
    </div>
</div>

<div class="text-center" style="margin:20px 0;color:#777;">
    <small>
        KDP Hook Explorer v1.0.0 —
        Free Open Source PrestaShop Developer Tool by
        <a href="https://kdpinfusion.com/" target="_blank">KDP Infusion</a>
    </small>
</div>

<script>
$(document).ready(function () {
    $('.hook-details-btn').on('click', function () {
        var hookId = $(this).data('hook-id');
        var content = $('#hook-data-' + hookId).html();

        if (!content) {
            content = '<div class="alert alert-warning">No module details found for this hook.</div>';
        }

        $('#hookModulesContent').html(content);
        $('#hookModulesModal').modal('show');
    });
});
</script>