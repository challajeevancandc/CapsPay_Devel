/**
 * This class is the view model for the security Departments detail view .
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.security.departments.DepartmentsModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.security-departments-viewmodel',
	requires : ['CapsPay.model.security.Department'],
	stores : {
		securityDepartments : {
			model : 'CapsPay.model.security.Department',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'departmentController/getDepartmentList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		
		userNameComboList : {
			fields : ['securityUserId', 'securityUserName'],
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'departmentController/getUserNameList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		
		supervisorComboList : {
			fields : ['supervisorUserId', 'supervisorUserName'],
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'departmentController/getSupervisorList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		
		titleComboList : {
			fields : ['titleId', 'titleName'],
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'departmentController/getTitleList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},

		departmentComboList : {
			fields : ['departmentName'],
			data : [{
				"departmentName" : "ADJ"
			}, {
				"departmentName" : "CM"
			}, {
				"departmentName" : "FTV"
			}, {
				"departmentName" : "LV"
			}, {
				"departmentName" : "MT"
			}, {
				"departmentName" : "OPS"
			}, {
				"departmentName" : "TAX"
			}, {
				"departmentName" : "ACCTG"
			}]
		}
	}
});