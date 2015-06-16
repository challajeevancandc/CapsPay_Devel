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
		servicePath : 'resources/data/'
	},
	constructor : function(config) {
		this.initConfig(config);

	}

});