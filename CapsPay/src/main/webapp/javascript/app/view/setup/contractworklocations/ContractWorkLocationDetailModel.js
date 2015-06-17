/**
 * This class is the view model for the set up contract work locations detail view  of the application.
 * @author kshahu
 * 
 */
Ext.define('CapsPay.view.setup.contractworklocations.ContractWorkLocationDetailModel', {
    extend: 'Ext.app.ViewModel',
    requires:['CapsPay.model.setup.Contracts','CapsPay.model.ComboModel'],
    alias: 'viewmodel.setupcontractworklocationsdetailviewmodel',
	stores:{
		/*Contracts store declaration*/
		setupContractWorkLocationsList:{
			model:'CapsPay.model.setup.Contracts',
			 autoLoad: true,
			 proxy: {
		            type: 'ajax',
		            url:'contractWorkLocationController/getContractWorkLocationsList',
		            reader: {
		                type: 'json',
		                rootProperty: 'd'
		            }
		        }
		},
		workLocationCodeList:{
			model:'CapsPay.model.ComboModel',
			autoLoad: true,
			proxy: {
		            type: 'ajax',
		            url:'commonController/getWorkLocationCodeList',
		            reader: {
		                type: 'json',
		                rootProperty: ''
		            }
		        }
		},
		contractList:{
			model:'CapsPay.model.setup.Contracts',
			autoLoad: true,
			proxy: {
		            type: 'ajax',
		            url:'commonController/getContractsList',
		            extraParams:{
		            	filterByParam:'deleted',
		            	orderByParam1:'contractName',
		            	orderByParam2:'contractType'
		            	
		            },
		            reader: {
		                type: 'json',
		                rootProperty: ''
		            }
		        }
		}
		/*declaration end*/
	}
});