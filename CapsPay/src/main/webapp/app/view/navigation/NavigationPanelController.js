/**
 * This is Left hand navigational view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.navigation.NavigationPanelController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.navigationctrl',

	/*
	 * onThemeComboRender : function() { 
	 * this.lookupReference('themeCmb').setValue( sessionStorage.getItem('newTheme')); 
	 * },
	 */

	/*
	 * onThemeChange : function(cmb, record) { // Adding new them into session storage 
	 * sessionStorage.removeItem('newTheme'); 
	 * sessionStorage.setItem('newTheme', cmb.getValue()); 
	 * // reload page after the change window.location.reload(); },
	 */

	onMenuRender : function(store, records, success) {
		if (store.getCount() > 0) {
			for (var i = 0; i < store.data.items.length; ) {
				var isChildNodes = true;
				if (store.data.items[i].data.securableName == '') {
					// remove the parent node if child items is not there(if no menu items under parent menu)
					if (!(store.data.items[i].childNodes.length > 0)) {
						store.removeAt(i);
						isChildNodes = false;
					}
				}
				if (isChildNodes) {
					i++;
				} else {
					i = 0;
				}
			}
		}
	},
	onMenuItemClick : function(view, record, item, index, e, eventArgs) {
		// get tabPanel object
		var tabPanel = Ext.ComponentQuery.query('#centerTabPanelItemId')[0];
		// show message if client header combo is not selected
		if (record.get('isClientHeaderDependent')) {
			if (Ext.ComponentQuery.query('#headerClientComboItemId')[0].getValue() == undefined) {
				Helper.showMessage('Alert', 'You must select a client in the header.', null, Ext.MessageBox.ALERT);
				return;
			}
		}
		if (record.get('isProjectHeaderDependent')) {
			if (Ext.ComponentQuery.query('#headerProjectComboItemId')[0].getValue() == undefined) {
				Helper.showMessage('Alert', 'You must select a project in the header.', null, Ext.MessageBox.ALERT);
				return;
			}
		}
		if (record.get('isBatchHeaderDependent')) {
			if (Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getValue() == undefined) {
				Helper.showMessage('Alert', 'You must select a batch in the header.', null, Ext.MessageBox.ALERT);
				return;
			}
		}
		/*
		 * if (record.get('parentId') === "root" && record.get('text') == "CapsPay App") { //Redirect to Main App this.redirectToApp(0); } else if (record.get('parentId') === "root" && record.get('text') == "Admin App") { //Redirect to Admin App this.redirectToApp(1); } else {
		 */
		if (record.get('parentId') != "root") {
			// code to update hash in url for routing
			var titleText = record.get('text');
			var icon = record.get('iconCls');
			var nodeText = record.get('text').replace(/ /g, '').replace('/', '');
			var hash = '!' + (nodeText || 'home');
			var itemSelector = '#' + nodeText;
			var isHelpFile = record.get('isHelpFile');
			if (Ext.ComponentQuery.query(itemSelector, tabPanel)[0] != undefined) {
				// updating the url for routing
				this.redirectTo(hash);
				/*
				 * var activeView = Ext.ComponentQuery.query(itemSelector,tabPanel)[0]; activeView.getController().onRefreshBtnClick();
				 */
				// to refresh only for invoice and pre-invoice screen
				if (nodeText == 'Pre-InvoiceAudit') {
					var preInvoiceView = Ext.ComponentQuery.query('main-eor-preinvoiceaudit')[0];
					if (preInvoiceView != undefined) {
						var preInvoiceController = preInvoiceView.getController();
						preInvoiceController.onRefreshBtnClick();
					}
				} else if (nodeText == 'Invoicing') {
					var invoiceView = Ext.ComponentQuery.query('main-eor-invoice')[0];
					if (invoiceView != undefined) {
						var invoiceController = invoiceView.getController();
						invoiceController.onRefreshBtnClick();
					}
				} else if (nodeText == 'Batches') {
					var batchView = Ext.ComponentQuery.query('project-batches')[0];
					if (batchView != undefined) {
						var batchController = batchView.getController();
						batchController.onRefreshBtnClick();
					}
				}
			} else {
				var xtypeOfView = record.get('xtype');
				if (xtypeOfView != '' && xtypeOfView != undefined && record.get('isWin') == undefined) {
					// code to open the new tab in tabpanel
					// if not exist in tabpanel
					this.openScreenAsTabItem(nodeText, titleText, icon, xtypeOfView, tabPanel, isHelpFile);
				} else {
					// Show popup window instead of tab item if IsWin =true
					Ext.widget(xtypeOfView);

				}
				// updating the url for routing
				this.redirectTo(hash);
			}
		} else if (record.get('parentId') == "root") {
			// code to update hash in url for routing
			var titleText = record.get('text');
			var icon = record.get('iconCls');
			var nodeText = record.get('text').replace(/ /g, '').replace('/', '');
			var hash = '!' + (nodeText || 'home');
			var itemSelector = '#' + nodeText;
			var isHelpFile = record.get('isHelpFile');
			if (Ext.ComponentQuery.query(itemSelector, tabPanel)[0] != undefined) {
				// updating the url for routing
				this.redirectTo(hash);

			} else {
				var xtypeOfView = record.get('xtype');
				if (xtypeOfView != '' && xtypeOfView != undefined && record.get('isWin') == undefined) {
					// code to open the new tab in tabpanel
					// if not exist in tabpanel
					this.openScreenAsTabItem(nodeText, titleText, icon, xtypeOfView, tabPanel, isHelpFile);
				} else {
					// Show popup window instead of tab item if IsWin =true
					Ext.widget(xtypeOfView);

				}
				// updating the url for routing
				this.redirectTo(hash);
			}
		}
		// }

	},

	// function to open new tab in tabpanel
	openScreenAsTabItem : function(nodeText, titleText, icon, xtypeofview, tabPanelObj, isHelpFile) {
		tabPanelObj.add({
			title : titleText,
			iconCls : icon,
			itemId : nodeText,
			xtype : xtypeofview,
			showHelpFile : isHelpFile,
			closable : true
		}).show();
	},

	// function to collapse or expand the menulist
	expandAndCollapseMenuList : function(btn, pressed, eOpts) {		
		if (pressed) {			
			btn.setIconCls('x-fa fa-minus-square');
			btn.setTooltip('Collapse All');
			this.getView().down('treepanel').expandAll();
		} else {
			btn.setIconCls('x-fa fa-plus-square');
			btn.setTooltip('Expand All');
			var treePanel = this.getView().down('treepanel');
			treePanel.collapseAll(function() {
				if (treePanel.getRootNode()) {
					var rootNode = treePanel.getRootNode();
					treePanel.expandNode(rootNode);
				}
			});
		}
	},
	resetMenuList : function(field) {
		// Will trigger the change listener
		field.reset();
	},
	filterMenuList : function(field) {
		var tree = field.up('treepanel'), v, matches = 0;
		try {
			v = new RegExp(field.getValue(), 'i');
			Ext.suspendLayouts();
			tree.store.filter({
				filterFn : function(node) {
					var children = node.childNodes, len = children && children.length,
					// Visibility of leaf nodes is
					// whether they pass the test.
					// Visibility of branch nodes
					// depends on them having visible
					// children.
					visible = node.isLeaf() ? v.test(node.get('text')) : false, i;

					// We're visible if one of our child
					// nodes is visible.
					// No loop body here. We are looping
					// only while the visible flag
					// remains false.
					// Child nodes are filtered before
					// parents, so we can check them
					// here.
					// As soon as we find a visible
					// child, this branch node must be
					// visible.
					for (i = 0; i < len && !(visible = children[i].get('visible')); i++ )
						if (visible && node.isLeaf()) {
							matches++;
						}
					return visible;
				},
				id : 'menuFilter'
			});
			// tree.down('#matches').setValue(matches);
			Ext.resumeLayouts(true);
		} catch (e) {
			field.markInvalid('Invalid regular expression');
		}
	},

	redirectToApp : function(isAdminApp) {
		/**
		 * isAdminApp = 1 -> means redirect to admin app isAdminApp = 0 -> means redirect to main app
		 */
		// Setting the isAdminApp config for navigation from main <-> admin
		Helper.setIsAdminApp(((isAdminApp == 1) ? true : false));
		var treeNavStore = this.getStore('navigationMenuList');
		// clear filters on tree store if any one is there
		/* treeNavStore.getFilters().clear(); */
		if (isAdminApp === 1) { // Load admin app menu
			treeNavStore.getProxy().url = CapsPay.util.Helper.getServicePath() + 'CapsPayMenuList.json';
		}/*
			 * else{ // Load main app menu treeNavStore.getProxy().url = CapsPay.util.Helper.getServicePath()+'MainAppMenuList.json'; } treeNavStore.getProxy().setExtraParams({ isAdmin : isAdminApp }); treeNavStore.load();
			 */
		var tabPanel = Ext.ComponentQuery.query('#centerTabPanelItemId')[0];
		tabPanel.removeAll();

		/*
		 * if (isAdminApp === 0) { if (Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getValue()) { this.openScreenAsTabItem("Timecards", "Timecards","timecards-icon", "batch-timecard", tabPanel); } }
		 */
	},

	onNavigationMenuRender : function() {
		var me = this;
		if (!Helper.isClientUser()) {
			me.getStore('navigationMenuList').load();
		} else {
			me.getStore('navigationMenuList').getProxy().setUrl(CapsPay.util.Helper.getServicePath() + 'CapsPayExternalUserMenuList.json');
			me.getStore('navigationMenuList').load();
			
			var navToolbar = me.lookupReference('searchNavToolbar');
			if (navToolbar) navToolbar.hide();
		}
	}
});
