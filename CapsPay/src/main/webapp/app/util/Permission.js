Ext.define('CapsPay.util.Permission', {
	alternateClassName : 'Permission',
	singleton : true,
	config : {
		// for external client settings
		// isClientUser : false,
		// isProjectUser : false,
		isMasterAdmin : false,
		userSecurablesList : null,
		userRolesList : null
	},
	constructor : function(config) {
		this.initConfig(config);
	},

	// function to check whether user has permission or not
	isUserAuthorized : function(menuName, delimiter) {
		if (Permission.getIsMasterAdmin()) {
			// Admin role is authorized for everything
			return true;
		} else {
			// check through the list of secureables for this user
			var userSecurables = this.getUserSecurablesList();
			if (userSecurables != null || userSecurables != undefined) {
				for (var i = 0; i < userSecurables.length; i++ ) {
					var index = (delimiter == null || Ext.isEmpty(delimiter)) ? -1 : userSecurables[i].securableName.lastIndexOf(delimiter);
					if (index == -1) {
						if (menuName == userSecurables[i].securableName) {
							return true;
						}
					} else {
						if (menuName == userSecurables[i].securableName.substring(0, index)) {
							return true;
						}
					}
				}
			}
		}
		return false;
	},

	isUserPermitable : function(menuName) {
		// This is the default behavior - delimiter is "_".
		return this.isUserAuthorized(menuName, "_");
	},

	isUserAdmin : function(userRoles) {
		var isAdmin = false;
		var userRoles = this.getUserRolesList();
		for (var i = 0; i < userRoles.length; i++ ) {
			if (userRoles[i] == 'Admin') {
				isAdmin = true;
				break;
			}
		}
		return isAdmin;
	}

});