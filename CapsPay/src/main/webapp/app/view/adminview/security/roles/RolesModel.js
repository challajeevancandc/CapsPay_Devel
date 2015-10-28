/**
 * Security - Role Detail viewmodel.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.security.roles.RolesModel',
{
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.security-roles-viewmodel',
	requires : [ 'CapsPay.model.security.Role',
			'CapsPay.model.security.Priviledge' ],
	stores : {
		roleList : {
			model : 'CapsPay.model.security.Role',
			autoLoad : true,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'roleController/getRolesList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		assignedPreviledgeListBasedUponRole : {
			model : 'CapsPay.model.security.Priviledge',
			autoLoad : true,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'roleController/getSecurableList',
//				url : 'roleDetailController/getAssignedPreviledgeListBasedUponRole',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	}

});