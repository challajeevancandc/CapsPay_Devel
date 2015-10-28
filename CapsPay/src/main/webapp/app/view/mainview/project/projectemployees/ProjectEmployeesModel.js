/**
 * Main's project - Project Employees viewmodel
 * 
 * @author svangara
 * 
 */
Ext.define('CapsPay.view.mainview.project.projectemployees.ProjectEmployeesModel',
{
	extend : 'Ext.app.ViewModel',
	requires : [ 'CapsPay.model.project.ProjectEmployees' ],
	alias : 'viewmodel.project-projectemployees-viewmodel',
	stores : {
		/* ProjectEmployees store declaration */
		projectEmployeesList : {
			model : 'CapsPay.model.project.ProjectEmployees',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : '',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		//for hire location combo list
		hireLocationComboList : {
			model : 'CapsPay.model.system.HireLocation',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'hireLocationController/getHireLocationComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	/* declaration end */
	}
});