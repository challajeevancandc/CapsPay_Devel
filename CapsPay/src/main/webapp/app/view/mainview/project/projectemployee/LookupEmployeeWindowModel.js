/**
 * Admin's setup - cost group details viewmodel
 * 
 * @author kshahu
 * 
 */
Ext.define('CapsPay.view.mainview.project.projectemployee.LookupEmployeeWindowModel',
{
	extend : 'Ext.app.ViewModel',
	requires : ['CapsPay.model.client.ClientEmployee'],
	alias : 'viewmodel.project-projectemployee-lookupemployeesearch-viewmodel',
	stores : {
		/* Employee store declaration */
		lookupEmployeeSearchList : {
			model : 'CapsPay.model.client.ClientEmployee',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'clientEmployeeController/getClientEmployeeSearchList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		
		projectEmployeeSearchByLookupEmployee : {
			model : 'CapsPay.model.project.ProjectEmployee',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'projectEmployeeController/getProjectEmployeeSearchByLookUp',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	/* declaration end */
	}
});