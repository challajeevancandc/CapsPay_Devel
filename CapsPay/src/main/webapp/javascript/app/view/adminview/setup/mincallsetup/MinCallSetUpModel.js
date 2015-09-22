/**
 * This class is the view model for the min-call-setup detail view .
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.mincallsetup.MinCallSetUpModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.setup-mincallsetup-viewmodel',
	requires : [ 'CapsPay.model.setup.MinCallSetUp' ],
	stores : {
		minCallSetUpList : {
			model : 'CapsPay.model.setup.MinCallSetUp',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'minimumCallSetupController/getMinimumCallSetupList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		unionLocalList : {
			model : 'CapsPay.model.setup.MinCallSetUp',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'minCallSetUpController/getUnionLocalList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		scheduleList : {
			model : 'CapsPay.model.setup.MinCallSetUp',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'minCallSetUpController/getScheduleList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		occCodeList : {
			model : 'CapsPay.model.setup.MinCallSetUp',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'minCallSetUpController/getOccCodeList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		//Budget combo list from lookup by BUDGET
		budgetList:{
			model:'CapsPay.model.system.LookUpTable',
			autoLoad: true,
			proxy: {
		            type: 'ajax',
		            url:'lookupController/getContractTypeList',
		            extraParams:{
		            	filterByParam:'BUDGET'		            	
		            },
		            reader: {
		                type: 'json',
		                rootProperty: ''
		            }
		        }
		},
		//Budget combo list from lookup by PROJECT-SPECIAL-RULE
		specialRuleList : {
			model:'CapsPay.model.system.LookUpTable',
			autoLoad: true,
			proxy: {
		            type: 'ajax',
		            url:'lookupController/getContractTypeList',
		            extraParams:{
		            	filterByParam:'PROJECT-SPECIAL-RULE'		            	
		            },
		            reader: {
		                type: 'json',
		                rootProperty: ''
		            }
		        }
		},
		//Budget combo list from lookup by PROJECT-CATEGORY
		projectCategoryList : {
			model:'CapsPay.model.system.LookUpTable',
			autoLoad: true,
			proxy: {
		            type: 'ajax',
		            url:'lookupController/getContractTypeList',
		            extraParams:{
		            	filterByParam:'PROJECT-CATEGORY'		            	
		            },
		            reader: {
		                type: 'json',
		                rootProperty: ''
		            }
		        }
		},
		workZoneList : {
			model : 'CapsPay.model.setup.MinCallSetUp',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'minCallSetUpController/getWorkZoneList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		
		dayTypeList : {
			model : 'CapsPay.model.setup.MinCallSetUp',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'minCallSetUpController/getDayTypeList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}

	}

});