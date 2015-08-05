/**
 * This class is the view model for the ProjectLocations view of project section in main app.
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.project.projectlocations.ProjectLocationsModel', {
    extend: 'Ext.app.ViewModel',
    alias: 'viewmodel.project-projectlocations-viewmodel',
    requires:['CapsPay.model.project.ProjectLocations'],
	stores:{
		projectLocationsList:{
			 model:'CapsPay.model.project.ProjectLocations',
			 autoLoad: false,
			 proxy: {
		            type: 'ajax',
		            url:'',
		            reader: {
		                type: 'json',
		                rootProperty: 'd'
		            }
		        }
		},
//		// for location combo list
//		locationComboList : {
//			model : 'CapsPay.model.system.Location',
//			autoLoad : true,
//			proxy : {
//				type : 'ajax',
//				url : 'locationController/getLocationComboList',
//				reader : {
//					type : 'json',
//					rootProperty : 'd'
//				}
//			}
//		},
	}
   
});