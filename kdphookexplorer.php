<?php
declare(strict_types=1);

if (!defined('_PS_VERSION_')) {
    exit;
}

class KdpHookExplorer extends Module
{
    public function __construct()
    {
        $this->name = 'kdphookexplorer';
        $this->tab = 'administration';
        $this->version = '1.0.0';
        $this->author = 'KDP Infusion';
        $this->need_instance = 0;
        $this->bootstrap = true;

        parent::__construct();

        $this->displayName = $this->l('KDP Hook Explorer');
        $this->description = $this->l('Explore PrestaShop hooks and see which modules are attached to each hook.');

        $this->ps_versions_compliancy = [
            'min' => '8.0.0',
            'max' => '9.9.99',
        ];

        $this->tabs = [
            [
                'name' => [
                    'en' => 'KDP Hook Explorer',
                ],
                'class_name' => 'AdminKdpHookExplorer',
                'parent_class_name' => 'AdminParentModulesSf',
                'wording' => 'KDP Hook Explorer',
                'wording_domain' => 'Modules.Kdphookexplorer.Admin',
            ],
        ];
    }

    public function install(): bool
    {
        return parent::install();
    }

    public function uninstall(): bool
    {
        return parent::uninstall();
    }

    public function getContent()
    {
        Tools::redirectAdmin(
            $this->context->link->getAdminLink('AdminKdpHookExplorer')
        );
    }
}