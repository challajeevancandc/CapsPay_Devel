/**
 * This singleton class is used to provide some variable value throughout
 * application like global variable
 * 
 * @author kshahu
 */

Ext.define('CapsPay.util.Helper', {
	alternateClassName : 'Helper',
	singleton : true,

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
		defaultPageSize : 20
	},
	constructor : function(config) {
		this.initConfig(config);

	},
	//common function to reload the grid after selection of combo value for example based upon contracts - load data in grid
	getStoreRecordsBasedUponId:function(store,cmb){
		var val = cmb.getValue();
		var proxy =store.getProxy();
		
    	// delete existing params and add new extra params to store
		delete(proxy.extraParams[cmb.valueField]);
		if (store.lastOptions && store.lastOptions.params) {
			delete(proxy.lastOptions.params[cmb.valueField]);
		}
		if(val!='' && val!=undefined) {
			proxy.extraParams[cmb.valueField] = val;
		}

		// reload store
		store.load();
	},
	// Common code to display the msg like informational/error/warning/question
	showMsg:function(titleText,infoMsg,btn,showIcon){
		 Ext.MessageBox.show({
	           title: titleText,
	           msg: infoMsg,
	           buttons: Ext.MessageBox.OK,
	           animateTarget: btn.el,
	          // fn: showResult,
	           icon: showIcon 
	       });
	}

});