/**
 * Security - Role Detail viewmodel.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.security.users.UserDetailModel',
				{
					extend : 'Ext.app.ViewModel',
					alias : 'viewmodel.security-userdetail-viewmodel',
					requires : [ 'CapsPay.model.security.Role',
							'CapsPay.model.security.User' ],
					stores : {
						userList : {
							model : 'CapsPay.model.security.User',
							autoLoad : true,
							autoDestroy : true,
							proxy : {
								type : 'ajax',
								url : 'userDetailController/getUserList',
								reader : {
									type : 'json',
									rootProperty : ''
								}
							}
						},
						assignedRoleListBasedUponUser : {
							model : 'CapsPay.model.security.Role',
							autoLoad : false,
							autoDestroy : true,
							proxy : {
								type : 'ajax',
								url : 'userDetailController/getAssignedRoleListBasedUponUser',
								reader : {
									type : 'json',
									rootProperty : ''
								}
							}
						},
						officeList : {
							model : 'CapsPay.model.security.User',
							autoLoad : false,
							autoDestroy : true,
							proxy : {
								type : 'ajax',
								url : 'userDetailController/getOfficeList',
								reader : {
									type : 'json',
									rootProperty : ''
								}
							}
						}
					}

				});