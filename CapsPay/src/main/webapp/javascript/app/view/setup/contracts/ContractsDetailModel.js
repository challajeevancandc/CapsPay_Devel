/**
 * This class is the view model for the set up contracts detail view  of the application.
 * @author kshahu
 * 
 */
Ext.define('CapsPay.view.setup.contracts.ContractsDetailModel', {
    extend: 'Ext.app.ViewModel',
    requires:['CapsPay.model.setup.Contracts'],
    alias: 'viewmodel.setupcontractsdetailviewmodel',
	stores:{
		/*Contracts store declaration*/
		setUpContractsList:{
			model:'CapsPay.model.setup.Contracts',
			 autoLoad: true,
			// remoteFilter:true,
			 proxy: {
		            type: 'ajax',
		            url:'contractController/getContractsList',
		            reader: {
		                type: 'json',
		                rootProperty: 'd'
		            }
		        }
		},
		timeRoundingDayMinsList:{
			model:'CapsPay.model.ComboModel',
			autoLoad: true,
			proxy: {
		            type: 'ajax',
		            url:'commonController/getContractTypeList',
		            extraParams:{
		            	filterByParam:'TIME-ROUNDING-NUMBER'		            	
		            },
		            reader: {
		                type: 'json',
		                rootProperty: ''
		            }
		        }
		},
		otRoundingMinsList:{
			model:'CapsPay.model.ComboModel',
			autoLoad: true,
			proxy: {
		            type: 'ajax',
		            url:'commonController/getContractTypeList',
		            extraParams:{
		            	filterByParam:'OT-ROUNDING-NUMBER'		            	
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