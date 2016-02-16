/**
 * Crew Timecard  viewModel
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.timecard.crewtimecard.CrewTimecardModel', {
	extend : 'Ext.app.ViewModel',
	requires : [ 'CapsPay.model.timecard.TimecardDay', 
	             'CapsPay.model.system.Location',
	             'CapsPay.model.setup.Contracts', 
	             'CapsPay.model.setup.ContractUnionScheduleOccupation',
	             'CapsPay.model.setup.Union',
	             'CapsPay.model.setup.ContractUnionSchedule',
	             'CapsPay.model.system.WorkZone',
	             'CapsPay.model.system.WorkStatus',
	             'CapsPay.model.client.ClientProdJobNumber',
	             'CapsPay.model.system.HireLocation'
	             ],
	alias : 'viewmodel.crewtimecard-viewmodel',
	stores : {
		/* Crew Timecard store declaration */
		timecardDayList : {
			model : 'CapsPay.model.timecard.TimecardDay'
			/*	,
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'crewTimecardController/getTimecardDayList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}*/
		},
		/*timecardDayList : {
			model : 'CapsPay.model.timecard.TimecardDay',
			data : [{'workStartDate' : 'Fri 11/27/2015','workEndDate' : 'Fri 11/27/2015','workLocation': 'OR', 'unionLocal' : 'NON','jobTitle' : 'TOUR MANAGER','payType':'6-BONUS','productionJobNumber' : '','scale' : '1.0000','calculateRate' : '1000.0000','payUnits' : '1.0000','payAmount' : '1000.00','pensionHours' : '1.00'}]
		},*/
		eorEmpolyeeSearchList1 : {
			model : 'CapsPay.model.eor.EorEmployee',
			autoLoad : true,
			autoDestroy : true,
			remoteSort : true,
			pageSize : 100,//Helper.getDefaultPageSize(),
			startIndex : 0,
			remoteFilter : true,
			sorters : [ {
				property : "lastName",
				direction : "asc"
			} ],
			proxy : {
				type : 'ajax',
				extraParams : {
					'eorId' : 1,
					'ssn' : "111111111",
					'searchType':'',
					'lastName':'',
					'employeeId': 0,
					'phone':'',
					'corporation':'',
					'corporationFedId':'',
					'firstName' : ''
				},
				url : 'eorEmployeeController/getEorEmpolyeeSearchList',
				simpleSortMode : true,
				startParam : 'startIndex',
				limitParam : 'pageSize',
				sortParam : 'sortColumn',
				directionParam : 'sortDirection',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		
		// for Employee Search Combo
		eorEmployeeSearchComboList : {
			fields : [ 'searchType', 'searchBy' ],
			data : [ {
				"searchType" : "EmployeeId",
				"searchBy" : "Employee#"
			}, {
				"searchType" : "SSN",
				"searchBy" : "SSN#"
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
			}
			]
		},
		
		workLocationComboList : {
			model : 'CapsPay.model.system.Location',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				extraParams : {
					isExternalUser : 0
				},
				url : 'projectLocationController/getProjectWorkLocationComboList',
				reader : {
					type : 'json',
					rootProperty : ''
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
			data : [{'type' : 'Weekly', 'value' : 'Weekly'},
			        {'type' : 'Bi-Weekly', 'value' : 'Bi-Weekly'},
			        {'type' : 'Semi-Mthly', 'value' : 'Semi-Mthly'},
			        {'type' : 'Monthly', 'value' : 'Monthly'}]
		},
		
		rateUnitComboList : {
			fields : ['rateUnit', 'description'],
			data : [{'rateUnit' : 'HOUR', 'description' : 'Hour'},
			        {'rateUnit' : 'DAY', 'description' : 'Day'},
			        {'rateUnit' : 'WEEK', 'description' : 'Week'}]
		},
		
		sickOrVacationComboList : {
			fields : ['sickOrVacation', 'description'],
			data : [{'sickOrVacation' : '', 'description' : ''},
			        {'sickOrVacation' : 'S', 'description' : 'Sick'},
			        {'sickOrVacation' : 'V', 'description' : 'Day'}
			        ]
		},
		
		hireLocationComboList : {
			model : 'CapsPay.model.system.HireLocation',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'hireLocationController/getHireLocationComboListForTimecard',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		
		clientProductionJobNumberComboList : {
			model : 'CapsPay.model.client.ClientProdJobNumber',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'clientProdJobNumberController/getClientProdJobNumberComboListForTimecard',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		
		workZoneComboList : {
			model : 'CapsPay.model.system.WorkZone',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'workZoneController/getWorkZoneComboListByUnionId',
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
		}
	}
});