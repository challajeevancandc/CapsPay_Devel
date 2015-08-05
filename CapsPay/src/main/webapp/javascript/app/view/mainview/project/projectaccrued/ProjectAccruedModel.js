/**
 * This class is the view model for the ProjectAccrued view of project section in main app.
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.project.projectaccrued.ProjectAccruedModel', {
    extend: 'Ext.app.ViewModel',
    alias: 'viewmodel.project-projectaccrued-viewmodel',
    requires:['CapsPay.model.project.ProjectAccrued'],
	stores:{
		projectAccruedList:{
			 model:'CapsPay.model.project.ProjectAccrued',
			 autoLoad: false,
			 proxy: {
		            type: 'ajax',
		            url:'',
		            reader: {
		                type: 'json',
		                rootProperty: 'd'
		            }
		        }
		}
	}
   
});