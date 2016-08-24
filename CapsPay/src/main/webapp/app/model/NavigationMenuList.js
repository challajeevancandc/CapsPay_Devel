Ext.define('CapsPay.model.NavigationMenuList', {
	extend : 'Ext.data.TreeModel',
	fields : [{
		name : 'text'
	}, {
		name : 'leaf'
	}, {
		name : 'iconCls'
	}],
	listeners : {
		beforeappend : function(currentNode, newNode, eOpts) {
			var menu = newNode.get('securableName');
			if (menu) {
				if (newNode.get('securableName').indexOf('-') == -1) {
					if (Permission.isUserPermitable(menu)) {
						if (Helper.isClientUser()) {
							if (Helper.getCurrentClientData().clientType == "COMMERCIAL" && menu =='EmProjectEmployee') { 
								return false;
							} else {
								return true;
							}							
						} else {
							return true;
						}
					} else {
						return false;
					}
				}
			}
		},
		append : function(currentNode, newNode, eOpts) {
		}
	}
});