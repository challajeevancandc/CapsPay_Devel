/**
 * Crew Timecard viewModel
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.timecard.onedaysagtimecard.OneDaySagTimecardModel', {
	extend : 'Ext.app.ViewModel',
	requires : ['CapsPay.model.setup.ContractUnionScheduleOccupation', 'CapsPay.model.setup.Union', 'CapsPay.model.eor.EorEmployee'],
	alias : 'viewmodel.onedaysagtimecard-viewmodel',
	stores : {
		/* one day sag Timecard store declaration */
		eorEmpolyeeSearchList : {
			model : 'CapsPay.model.eor.EorEmployee',
			autoLoad : false,
			autoDestroy : true,
			remoteSort : true,
			pageSize : 100,// Helper.getDefaultPageSize(),
			startIndex : 0,
			remoteFilter : true,
			sorters : [{
				property : 'lastName',
				direction : 'asc'
			}],
			proxy : {
				type : 'ajax',
				url : 'eorEmployeeController/getEorEmployeeSearchByParams',
				simpleSortMode : true,
				startParam : 'startIndex',
				limitParam : 'pageSize',
				sortParam : 'sortColumn',
				directionParam : 'sortDirection',
				actionMethods : {
					read : 'GET'
				},
				jsonData : true,
				reader : {
					type : 'json',
					rootProperty : 'data',
					totalProperty : 'total'
				}
			}
		},

		jobTitleComboList : {
			model : 'CapsPay.model.setup.ContractUnionScheduleOccupation',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'contractUnionScheduleOccupationController/getOccupationComboListForTimecard',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},

		workStatusComboList : {
			model : 'CapsPay.model.system.WorkStatus',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'workStatusController/getWorkStatusComboListByUnionId',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},

		unionLocalComboList : {
			model : 'CapsPay.model.setup.Union',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'unionController/getUnionLocalComboListForTimecard',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		
		taxFrequencyComboList : {
			fields : ['type', 'value'],
			data : [{
				'type' : 'W',
				'value' : 'Weekly'
			}, {
				'type' : 'BW',
				'value' : 'Bi-Weekly'
			}, {
				'type' : 'SM',
				'value' : 'Semi-Monthly'
			}, {
				'type' : 'M',
				'value' : 'Monthly'
			}]
		},

		eorEmployeeSearchComboList : {
			fields : ['searchType', 'searchBy'],
			data : [{
				"searchType" : "SSN",
				"searchBy" : "SSN#"
			}, {
				"searchType" : "ETCEmployeeID",
				"searchBy" : "ETC Employee ID"
			},{
				"searchType": "clientEmployeeAlternateID",
				"searchBy": "Alternate ID"
			}, {
				"searchType" : "SSN4LastName",
				"searchBy" : "Last 4 of SSN# + Last Name"
			}, {
				"searchType" : "Names",
				"searchBy" : "Last Name, First Name"
			}, {
				"searchType" : "Phone",
				"searchBy" : "Phone"
			}, {
				"searchType" : "Corp",
				"searchBy" : "Corporation name"
			}, {
				"searchType" : "CorpFedId",
				"searchBy" : "Corporation Federal ID"
			}]
		}
	}
});