/**
 * This class is the view model for the set up contract-union-schedule detail view .
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.contractunionschedules.ContractUnionScheduleModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.setup-contractunionschedule-viewmodel',
	requires : [ 'CapsPay.model.setup.ContractUnionSchedule', 'CapsPay.model.setup.Contracts' ],
	stores : {
		setupContractUnionSchedules : {
			model : 'CapsPay.model.setup.ContractUnionSchedule',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url :'contractUnionScheduleController/getContractUnionScheduleList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		setupContractUnionLocals : {
			model : 'CapsPay.model.setup.ContractUnionSchedule',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url :'contractUnionController/getContractUnionComboListByContractId',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		
		//for timecard type Combo list
		timeCardTypeList: {
			model : 'CapsPay.model.setup.ContractUnionSchedule',
//			fields: ['timeCardTypeId', 'timeCardType'],
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url :'timeCardTypeController/getTimeCardTypeList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
			
//			timeCardTypeController/getTimeCardTypeList
			/*
			fields: ['timeCardType', 'tcTypeDescription'],
		    data : [
		        {"timeCardType":"1DSAG", "tcTypeDescription":"1-Day SAG"},
		        {"timeCardType":"7DSAG", "tcTypeDescription":"7-Day SAG"},
		        {"timeCardType":"CREW", "tcTypeDescription":"Commercial Crew"},
		        {"timeCardType":"CREW2", "tcTypeDescription":"Other Crew"},
		        {"timeCardType":"VENUE", "tcTypeDescription":"Venue Crew"},
		        {"timeCardType":"HRC", "tcTypeDescription":"Hour Card"}
		        //...
		    ]
		*/},
		
		//for sum of total Combo list
		sumTotalList:{
			fields: ['sumTotal', 'sumTotalDescription'],
		    data : [
		        {"sumTotal":"D", "sumTotalDescription":"Daily"},
		        {"sumTotal":"W", "sumTotalDescription":"Weekly"}
		        //...
		    ]
		},
		// for contract name combo list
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
		}

	}

});