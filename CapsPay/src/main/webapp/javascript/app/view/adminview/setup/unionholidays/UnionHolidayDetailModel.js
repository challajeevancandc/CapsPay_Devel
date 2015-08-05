/**
 * This class is the view model for the set up union holiday detail view  of the application.
 * @author kshahu
 * 
 */
Ext.define('CapsPay.view.adminview.setup.unionholidays.UnionHolidayDetailModel', {
    extend: 'Ext.app.ViewModel',
    requires:['CapsPay.model.setup.UnionHoliday'],
    alias: 'viewmodel.setup-unionholidaydetail-viewmodel',
	stores:{
		/*Union holiday store declaration*/
		setupUnionHolidaysList:{
			model:'CapsPay.model.setup.UnionHoliday',
			 autoLoad: false,
			 proxy: {
		            type: 'ajax',
		            url:'unionHolidayController/getUnionHolidaysList',
		            reader: {
		                type: 'json',
		                rootProperty: 'd'
		            }
		        }
		},
		
		setupContractUnionLocals : {
			model : 'CapsPay.model.setup.ContractUnionBenefit',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url :'contractUnionBenefitController/getContractUnionLocalList',// CapsPay.util.Helper.getServicePath()+'Employees.json',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
		/*declaration end*/
	}
});