/**
 * This class is the view model for the set up union holiday detail view  of the application.
 * @author kshahu
 * 
 */
Ext.define('CapsPay.view.adminview.setup.unionholidays.UnionHolidayModel', {
    extend: 'Ext.app.ViewModel',
    requires:['CapsPay.model.setup.UnionHoliday'],
    alias: 'viewmodel.setup-unionholiday-viewmodel',
	stores:{
		/*Union holiday store declaration*/
		setupUnionHolidaysList:{
			model:'CapsPay.model.setup.UnionHoliday',
			 autoLoad: false,
			 proxy: {
		            type: 'ajax',
		            url:'unionHolidayController/getUnionHolidayList',
		            reader: {
		                type: 'json',
		                rootProperty: 'd'
		            }
		        }
		},
		contractList : {
			model : 'CapsPay.model.setup.Contracts',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'contractController/getContractComboList',
				extraParams : {
					filterByParam : 'deleted',
					orderByParam1 : 'contractName',
					orderByParam2 : 'contractType'
				},
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		contractUnionComboListByContractId : {
			model : 'CapsPay.model.setup.ContractUnion',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'contractUnionController/getContractUnionComboListByContractId',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
		/*declaration end*/
	}
});