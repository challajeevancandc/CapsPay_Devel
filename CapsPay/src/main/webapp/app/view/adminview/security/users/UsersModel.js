/**
 * Security - Role Detail viewmodel.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.security.users.UsersModel',
{
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.security-users-viewmodel',
	requires : [ 'CapsPay.model.security.Role',
			'CapsPay.model.security.User','CapsPay.model.setup.Office' ],
	stores : {
		userList : {
			model : 'CapsPay.model.security.User',
			autoLoad : true,
			autoDestroy : true,
			remoteSort : true,
			pageSize : 500,//Helper.getDefaultPageSize(),
			startIndex : 0,
			remoteFilter : true,
			sorters : [ {
				property : 'userId',
				direction : 'asc'
			} ],
			proxy : {
				type : 'ajax',
				url : 'userController/getUserList',
				simpleSortMode : true,
				startParam : 'startIndex',
				limitParam : 'pageSize',
				sortParam : 'sortColumn',
				directionParam : 'sortOrder',
				actionMethods : {
					read : 'GET'
				},
				jsonData : true,
				reader : {
					type : 'json',
					rootProperty : 'data',
					totalProperty : 'total'
				}
			}
		/*
			model : 'CapsPay.model.security.User',
			autoLoad : true,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'userController/getUserList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		*/},
		assignedRoleListBasedUponUser : {
			model : 'CapsPay.model.security.Role',
			autoLoad : true,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'userController/getUserRoleList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		officeList : {
			model : 'CapsPay.model.setup.Office',
			autoLoad : true,
			autoDestroy : true,
			proxy : {
				extraParams : {
					isVirtualOffice : 0
				},
				type : 'ajax',
				url : 'officeController/getOfficeComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	}

});