/**
 * This class is the view model for the set up contracts detail view  of the application.
 * @author kshahu
 * 
 */
Ext.define('CapsPay.view.adminview.setup.contracts.ContractsModel', {
    extend: 'Ext.app.ViewModel',
    requires:['CapsPay.model.setup.Contracts'],
    alias: 'viewmodel.setup-contracts-viewmodel',
	stores:{
		/*Contracts store declaration*/
		setUpContractsList : {
			model : 'CapsPay.model.setup.Contracts',
			autoLoad : true,
			autoDestroy:true,
			proxy : {
				type : 'ajax',
				url : 'contractController/getContractsList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		// for contract type combo list
		contractTypeComboList : {
			model : 'CapsPay.model.system.LookUpTable',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'lookupController/getContractTypeList',
				extraParams : {
					lookupName : 'CONTRACT-TYPE'
				},
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		timeRoundingDayMinsComboList:{
			model:'CapsPay.model.system.LookUpTable',
			autoLoad: true,
			proxy: {
		            type: 'ajax',
		            url:'lookupController/getContractTypeList',
		            extraParams:{
		            	lookupName:'TIME-ROUNDING-NUMBER'		            	
		            },
		            reader: {
		                type: 'json',
		                rootProperty: ''
		            }
		        }
		},
		otRoundingMinsComboList:{
			model:'CapsPay.model.system.LookUpTable',
			autoLoad: true,
			proxy: {
		            type: 'ajax',
		            url:'lookupController/getContractTypeList',
		            extraParams:{
		            	lookupName:'OT-ROUNDING-NUMBER'		            	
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