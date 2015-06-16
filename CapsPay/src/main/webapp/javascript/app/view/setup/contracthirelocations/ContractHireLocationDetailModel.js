/**
 * This class is the view model for the set up contract hire locations detail view  of the application.
 * @author kshahu
 * 
 */
Ext.define('CapsPay.view.setup.contracthirelocations.ContractHireLocationDetailModel', {
    extend: 'Ext.app.ViewModel',
    requires:['CapsPay.model.setup.Contracts','CapsPay.model.system.HireLocation'],
    alias: 'viewmodel.setupcontracthirelocationsdetailviewmodel',
	stores:{
		/*Contract hire locations store declaration*/
		setupContractHireLocationsList:{
			model:'CapsPay.model.setup.Contracts',
			 autoLoad: false,
			 proxy: {
		            type: 'ajax',
		            url:'contractController/getContractHireLocationsList',
		            reader: {
		                type: 'json',
		                rootProperty: 'd'
		            }
		        }
		},
		hireLocationList:{
			model:'CapsPay.model.system.HireLocation',
			autoLoad: true,
			proxy: {
		            type: 'ajax',
		            url:'commonController/getHireLocationList',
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