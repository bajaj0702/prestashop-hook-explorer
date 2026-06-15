<?php

class AdminKdpHookExplorerController extends ModuleAdminController
{
    public function __construct()
    {
        $this->bootstrap = true;
        parent::__construct();
    }

    public function initContent()
    {
        parent::initContent();

        $hookSearch = trim((string) Tools::getValue('hook', ''));
        $moduleSearch = trim((string) Tools::getValue('module_name', ''));
        $statusFilter = Tools::getValue('status_filter', 'all');


        $hooks = $this->getHooksData($hookSearch, $moduleSearch, $statusFilter);

        if (Tools::getValue('export') === 'csv') {
            $this->exportCsv($hooks);
        }

        $summary = [
            'total_hooks' => count($hooks),
            'total_attached_modules' => array_sum(array_column($hooks, 'module_count')),
            'empty_hooks' => count(array_filter($hooks, function ($hook) {
                return (int) $hook['module_count'] === 0;
            })),
        ];

        $this->context->smarty->assign([
            'hooks' => $hooks,
            'summary' => $summary,
            'hook_search' => $hookSearch,
            'module_search' => $moduleSearch,
            'current_url' => $this->context->link->getAdminLink('AdminKdpHookExplorer'),
            'status_filter' => $statusFilter,
            'token' => Tools::getAdminTokenLite('AdminKdpHookExplorer'),
        ]);

        $this->setTemplate('hooks.tpl');
    }

    private function getHooksData(string $hookSearch = '', string $moduleSearch = '', string $statusFilter = 'all'): array
    {
        $where = '1';

        if ($hookSearch !== '') {
            $where .= ' AND h.name LIKE "%' . pSQL($hookSearch) . '%"';
        }

        if ($moduleSearch !== '') {
            $where .= ' AND m.name LIKE "%' . pSQL($moduleSearch) . '%"';
        }

        $sql = '
            SELECT
                h.id_hook,
                h.name AS hook_name,
                h.title AS hook_title,
                h.description AS hook_description,
                m.id_module,
                m.name AS module_name,
                m.active AS module_active,
                hm.position
            FROM ' . _DB_PREFIX_ . 'hook h
            LEFT JOIN ' . _DB_PREFIX_ . 'hook_module hm
                ON h.id_hook = hm.id_hook
            LEFT JOIN ' . _DB_PREFIX_ . 'module m
                ON hm.id_module = m.id_module
            WHERE ' . $where . '
            ORDER BY h.name ASC, hm.position ASC
        ';

        $rows = Db::getInstance()->executeS($sql);

        $hooks = [];

        foreach ($rows as $row) {
            $hookId = (int) $row['id_hook'];

            if (!isset($hooks[$hookId])) {
                $hooks[$hookId] = [
                    'id_hook' => $hookId,
                    'hook_name' => $row['hook_name'],
                    'hook_title' => $row['hook_title'],
                    'hook_description' => $row['hook_description'],
                    'modules' => [],
                    'module_count' => 0,
                ];
            }

            if (!empty($row['id_module'])) {
                $hooks[$hookId]['modules'][] = [
                    'id_module' => (int) $row['id_module'],
                    'module_name' => $row['module_name'],
                    'module_active' => (int) $row['module_active'],
                    'position' => (int) $row['position'],
                ];

                $hooks[$hookId]['module_count']++;
            }
        }

        if ($statusFilter === 'empty') {
            $hooks = array_filter($hooks, function ($hook) {
                return (int) $hook['module_count'] === 0;
            });
        }

        if ($statusFilter === 'inactive') {
            $hooks = array_filter($hooks, function ($hook) {
                foreach ($hook['modules'] as $module) {
                    if ((int) $module['module_active'] === 0) {
                        return true;
                    }
                }

                return false;
            });
        }

        return array_values($hooks);
    }

    private function exportCsv(array $hooks): void
    {
        header('Content-Type: text/csv; charset=utf-8');
        header('Content-Disposition: attachment; filename=kdp-hook-explorer-report.csv');

        $output = fopen('php://output', 'w');

        fputcsv($output, [
            'Hook ID',
            'Hook Name',
            'Hook Title',
            'Module Count',
            'Module Name',
            'Module Position',
            'Module Status',
        ]);

        foreach ($hooks as $hook) {
            if (empty($hook['modules'])) {
                fputcsv($output, [
                    $hook['id_hook'],
                    $hook['hook_name'],
                    $hook['hook_title'],
                    0,
                    'No module attached',
                    '',
                    '',
                ]);

                continue;
            }

            foreach ($hook['modules'] as $module) {
                fputcsv($output, [
                    $hook['id_hook'],
                    $hook['hook_name'],
                    $hook['hook_title'],
                    $hook['module_count'],
                    $module['module_name'],
                    $module['position'],
                    $module['module_active'] ? 'Active' : 'Inactive',
                ]);
            }
        }

        exit;
    }
}