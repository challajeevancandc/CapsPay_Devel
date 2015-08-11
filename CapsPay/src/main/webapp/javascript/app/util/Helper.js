/**
 * This singleton class is used to provide some variable value throughout
 * application like global variable
 * 
 * @author kshahu
 */

Ext.define('CapsPay.util.Helper', {
	alternateClassName : 'Helper',
	singleton : true,
	// mixins: ['CapsPay.view.routing.Routes'],
	/* add all constants here */
	SAVED_MSG : "Saved successfully.",
	DELETED_MSG : "Deleted successfully.",
	UPDATED_MSG : "Updated successfully.",
	CREATE_OPERATION : "create",
	UPDATE_OPERATION : 'update',
	DELETE_OPERATION : "delete",
	DUPLICATE_OPERATION : "duplicate",
	COPY_OPERATION : "copy",
	SAVING_MSG : "Saving...",
	UPDATING_MSG : 'Updating...',
	DELETING_MSG : "Deleting...",
	/* end */

	config : {
		servicePath : 'resources/data/',
		defaultDateFormat : 'Y-m-d',
		defaultDateTimeFormat : 'Y-m-d h:i:s',
		defaultCurrencySymbol : '$',
		defaultCulture : 'en-us',
		defaultCountry : 'USA',
		defaultPageSize : 20,
		appLogo : '../CapsPay/resources/images/logo.png',
		//for external client settings
		isClientUser : false,
		//permission level settings
		isReadWritePermission : true
	},
	constructor : function(config) {
		this.initConfig(config);

	},
	removeFilters:function(gridObj) {
			var len = gridObj.getColumns().length;
			var columns = gridObj.getColumns();
			// To remove the text from filter
			for (var i = 0; i < len; i++) {
				var filter = columns[i].filter;
				if (columns[i].xtype != 'rownumberer'
						&& filter.inputItem != undefined) {

					if (filter.type == 'int'
							|| filter.type == 'float') {
						filter.filter.setValue({
							eq : null,
							lt : null,
							gt : null
						});
					} else if (filter.type == 'date') {
						filter.filter.setValue({
							on : null,
							after : null,
							before : null
						});
					} else if (filter.type == 'boolean'
							&& filter.dataIndex == 'IsActive'
							&& filter.defaultValue) {
						filter.filter.setValue(true);
					} else {
						filter.filter.setValue("");
					}

				}
			}
			// To remove the all filters
			gridObj.clearFilters(true);
		},
	//Common Function to Show Screen if not openend as tab item
	showScreen : function(nodeText, titleText, icon,xtypeofview,viewController) { 
		var nodeText = nodeText
		.replace(/ /g, '').replace('/', '');
		var hash = '!' + (nodeText || 'home');
		var itemSelector = '#' + nodeText;
		//Get Tabpanel Object
		var tabPanel=Ext.ComponentQuery.query('#centerTabPanelItemId')[0];
		//Check timecards screen open or not if not open then open
		if (Ext.ComponentQuery.query(itemSelector,
				tabPanel)[0] != undefined) {
			// updating the url for routing
			viewController.redirectTo(hash);
		} else {
			//Open new if not Opened
			tabPanel.add({
				title : titleText,
				iconCls : icon,
				itemId : nodeText,
				xtype : xtypeofview,
				closable : true
			}).show();
			// updating the url for routing
			viewController.redirectTo(hash);
		}
	},
	//common function to reload the grid after selection of combo value for example based upon contracts - load data in grid
	getStoreRecordsBasedUponId : function(store, cmb) {
		var val = cmb.getValue();
		var proxy = store.getProxy();

		// delete existing params and add new extra params to store
		delete (proxy.extraParams[cmb.valueField]);
		if (store.lastOptions && store.lastOptions.params) {
			delete (proxy.lastOptions.params[cmb.valueField]);
		}
		if (val != '' && val != undefined) {
			proxy.extraParams[cmb.valueField] = val;
		}

		// reload store
		store.load();
	},
	// Common code to display the msg like informational/error/warning/question
	showMsg : function(titleText, infoMsg, btn, showIcon) {
		Ext.MessageBox.show({
			title : titleText,
			msg : infoMsg,
			buttons : Ext.MessageBox.OK,
			animateTarget : btn != null ? btn.el : null,
			// fn: showResult,
			icon : showIcon
		});
	},
	//Confirmation popup - Pass Targeted function as parameter to the function
	showConfirmation : function(confirmMsg, title, targetFn) {
		Ext.Msg.show({
			title : (title != "") ? title : 'Confirm?',
			msg : (confirmMsg != "") ? confirmMsg
					: 'Are you sure you want to delete this row?',
			buttons : Ext.Msg.YESNO,
			icon : Ext.Msg.QUESTION,
			fn : targetFn

		});
	},
	//Progress popup - show progress window
	showProgressWin : function(msg, progressText) {
		//Progress msg
		Ext.MessageBox.show({
			msg : (msg != "") ? msg : 'Saving, please wait...',
			progressText : progressText,
			width : 300,
			wait : true,
			waitConfig : {
				interval : 200
			}
		});
	}

});