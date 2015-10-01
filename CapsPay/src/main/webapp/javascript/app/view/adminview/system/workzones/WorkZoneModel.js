/**
 * This class is the view model for the Work Zone detail view of system section in admin app.
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.system.workzones.WorkZoneModel', {
    extend: 'Ext.app.ViewModel',
    alias: 'viewmodel.system-workzone-viewmodel',
    requires:['CapsPay.model.system.WorkZone'],
	stores:{
		systemWorkZone:{
			 model:'CapsPay.model.system.WorkZone',
			 autoLoad: false,
			 proxy: {
		            type: 'ajax',
		            url:'workZoneController/getWorkZoneList',
		            reader: {
		                type: 'json',
		                rootProperty: ''
		            }
		        }
		},
		unionComboListByContractType : {
			model : 'CapsPay.model.setup.Union',
//			fields : [{name : 'unionId'},{name : 'unionLocalId'},{name : 'parentUnion'},{name : 'description'}],
			autoLoad : false,
//			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'unionController/getUnionComboListByContractType',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
	}
   
});