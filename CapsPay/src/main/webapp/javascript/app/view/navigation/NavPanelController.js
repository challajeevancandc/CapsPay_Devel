/**
 * This is Left hand navigational view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.navigation.NavPanelController',
{
	extend : 'Ext.app.ViewController',
	alias : 'controller.navpanelctrl',
	onThemeComboRender : function() {
		this.lookupReference('themeCmb').setValue(
				sessionStorage.getItem('newTheme'));
	},
	onThemeChange : function(cmb, record) {
		// Adding new them into session storage
		sessionStorage.removeItem('newTheme');
		sessionStorage.setItem('newTheme', cmb.getValue());
		// reload page after the change
		window.location.reload();
	},
	onNavMenuItemClick : function(view, rec, item, index, e,
			eventArgs) {
		
		if (rec.get('parentId') === "root"
				&& rec.get('text') == "Main App") {
			//Redirect to Main App
			this.redirectToApp(0);
		} else if (rec.get('parentId') === "root"
				&& rec.get('text') == "Admin App") {
			//Redirect to Admin App
			this.redirectToApp(1);
		} else {
			if (rec.get('parentId') != "root") {
				// code to update hash in url for routing
				var titleText = rec.get('text');
				var icon = rec.get('iconCls');
				var nodeText = rec.get('text')
						.replace(/ /g, '').replace('/', '');
				var hash = '!' + (nodeText || 'home');
				var itemSelector = '#' + nodeText;
				var tabPanelObj = this.getView().up().down(
						'#centerTabPanelItemId');
				if (Ext.ComponentQuery.query(itemSelector,
						tabPanelObj)[0] != undefined) {
					// updating the url for routing
					this.redirectTo(hash);
				} else {
					var xtypeOfView = rec.get('xtype');
					if (xtypeOfView != ''
							&& xtypeOfView != undefined && rec.get('isWin') == undefined) {
						// code to open the new tab in tabpanel
						// if not exist in tabpanel
						this.openScreenAsTabItem(nodeText, titleText,
								icon, xtypeOfView, tabPanelObj);
					} else {
						/*this.openScreenAsTabItem(nodeText, titleText,
								'employeedetail', tabPanelObj);*/
						//Show popup window instead of tab item if IsWin =true
						 Ext.widget(xtypeOfView);
						
					}
					// updating the url for routing
					this.redirectTo(hash);
				}
			}
		}

	},
	openScreenAsTabItem : function(nodeText, titleText, icon,
			xtypeofview, tabPanelObj) { // function to open new
										// tab in tabpanel
		tabPanelObj.add({
			title : titleText,
			iconCls : icon,
			itemId : nodeText,
			xtype : xtypeofview,
			closable : true
		}).show();
	},
	/*
	 * expandAllOnClick:function(){
	 * this.getView().down('treepanel').expandAll(); },
	 * collapseAllOnClick:function(){ var
	 * treePanel=this.getView().down('treepanel');
	 * treePanel.collapseAll(function(){
	 * if(treePanel.getRootNode()){ var
	 * rootNode=treePanel.getRootNode();
	 * treePanel.expandNode(rootNode); } }); },
	 */
	expandAndCollapseMenuList : function(btn, pressed, eOpts) { // function to collapse or expand the menulist
		if (pressed) {
			btn.setIconCls('collapse-icon');
			btn.setTooltip('Collapse All');
			this.getView().down('treepanel').expandAll();
		} else {
			btn.setIconCls('expand-icon');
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
			tree.store
					.filter({
						filterFn : function(node) {
							var children = node.childNodes, len = children
									&& children.length,

							// Visibility of leaf nodes is
							// whether they pass the test.
							// Visibility of branch nodes
							// depends on them having visible
							// children.
							visible = node.isLeaf() ? v
									.test(node.get('text'))
									: false, i;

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
							for (i = 0; i < len
									&& !(visible = children[i]
											.get('visible')); i++)
								;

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
	onMenuFilterClick : function(btn, pressed, eOpts) {
		if (pressed) {
			btn.setIconCls('filterX-icon');
			btn
					.setTooltip('Tree filtering is currently ON<br/> Click to turn tree filtering <b>OFF</b>');
		} else {
			btn.setIconCls('filter-icon');
			btn
					.setTooltip('Tree filtering is currently OFF<br/> Click to turn tree filtering <b>ON</b>');
		}
	},
	redirectToApp : function(isAdminApp){
		/**
		 * isAdminApp = 1 -> means redirect to admin app
		 * isAdminApp = 0 -> means redirect to main app
		 */
		
		var treeNavStore = this.getStore('navigationMenuList');
		if(isAdminApp === 1){ // Load admin app menu
			treeNavStore.getProxy().url = CapsPay.util.Helper.getServicePath()+'AdminAppMenuList.json';
		}else{ // Load main app menu
			treeNavStore.getProxy().url = CapsPay.util.Helper.getServicePath()+'MainAppMenuList.json';
		}
		treeNavStore.getProxy().setExtraParams({
			isAdmin : isAdminApp
		});
		treeNavStore.load();
		var tabPanel = Ext.ComponentQuery.query('#centerTabPanelItemId')[0];
		tabPanel.removeAll();
	}
});
