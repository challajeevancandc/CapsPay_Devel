/**
 * (west region)Left hand navigation view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.navigation.NavigationPanel', {
	extend : 'Ext.panel.Panel',
	requires : ['Ext.panel.Panel', 'Ext.tree.Panel', 'CapsPay.view.navigation.NavigationPanelController', 'CapsPay.view.navigation.NavigationPanelModel'],
	xtype : 'navigationpanel',
	title : 'Navigation',
	controller : 'navigationctrl',
	viewModel : {
		type : 'navigation'
	},
	layout : {
		type : 'vbox',
		align : 'stretch'
	},
	cls : 'headerBanner',
	// frame: true,
	// border:true,
	/*
	 * tbar : [ '->', { xtype : 'combo', fieldLabel : 'Theme', labelSeparator : '', cls : 'tbLblCls', valueField : 'value', width : '100%', displayField : 'name', labelWidth : 50, reference : 'themeCmb', bind : { store : '{themesList}' }, listeners : { select : 'onThemeChange', afterrender :
	 * 'onThemeComboRender' } } ],
	 */
	items : [{
		xtype : 'treepanel',
		useArrows : true,
		flex : 1,
		rootVisible : false,
		reference : 'treeMenuList',
		itemId : 'menuList',
		autoScroll : true,

		dockedItems : [{
			xtype : 'toolbar',
			reference : 'searchNavToolbar',
			dock : 'top',
			border : true,
			layout : {
				type : 'hbox',
				pack : 'start',
				align : 'stretch'
			},
			defaults : {
				labelWidth : 25
			},
			items : [{
				xtype : 'customtextfield',
				flex : 1,
				width : '100%',
				emptyText : 'Search...',
				labelWidth : 80,
				triggers : {
					clearImg : {
						cls : 'x-form-clear-trigger',
						handler : 'resetMenuList'
					}
				},
				listeners : {
					change : 'filterMenuList',
					buffer : 250
				}
			}, {
				xtype : 'button',
				tooltip : 'Collapse All',
				cls: 'expandCollapseCls',
				iconCls : 'x-fa fa-minus-square',
				pressed : true,
				enableToggle : true,
				listeners : {
					toggle : 'expandAndCollapseMenuList'
				}
			}]
		}],
		bind : {
			store : '{navigationMenuList}'
		},
		listeners : {
			itemclick : 'onMenuItemClick'
		}
	}],
	listeners : {
		afterrender : 'onNavigationMenuRender'
	}

});