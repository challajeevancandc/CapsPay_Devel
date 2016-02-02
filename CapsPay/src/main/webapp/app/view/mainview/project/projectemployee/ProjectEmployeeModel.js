/**
 * Main's project - Project Employees viewmodel
 * 
 * @author svangara
 * 
 */
Ext.define('CapsPay.view.mainview.project.projectemployee.ProjectEmployeeModel',
{
	extend : 'Ext.app.ViewModel',
	requires : [ 'CapsPay.model.project.ProjectEmployee','CapsPay.model.project.ProjectEmployeeOccupation' ],
	alias : 'viewmodel.project-projectemployee-viewmodel',
	stores : {
		/* ProjectEmployees store declaration */
		projectEmployeesList : {
			model : 'CapsPay.model.project.ProjectEmployee',
			autoLoad : false,
			autoDestroy : true,
			remoteSort : true,
			pageSize : 100,//Helper.getDefaultPageSize(),
			startIndex : 0,
			remoteFilter : true,
			sorters : [ {
				property : 'lastName',
				direction : 'asc'
			} ],
			proxy : {
				type : 'ajax',
				url : 'projectEmployeeController/getProjectEmployeeList',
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
		
		occupationListStore : {
	        model: 'CapsPay.model.project.ProjectEmployeeOccupation',
	        autoLoad : false,
//	        autoSync: true,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'projectEmployeeController/getProjectEmployeeOccupationList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
	        /*data : [{projectEmployeeOccupationId : 0}],
	        proxy: {
	            type: 'memory'
	        }*/
		},
		
		
		// am Dept combo list from lookup by AM-DEPARTMENT
		amDepartmentList : {
			model : 'CapsPay.model.system.LookUpTable',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'lookupController/getContractTypeList',
				extraParams : {
					lookupName : 'AM-DEPARTMENT'
				},
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		//for hire location combo list
		hireLocationComboList : {
			model : 'CapsPay.model.system.HireLocation',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'hireLocationController/getHireLocationComboList',
				reader : {
					type : 'json',
					rootProperty : ''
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
//							autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'contractUnionController/getContractUnionComboListByContractId',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		contractUnionScheduleComboListByUnionId : {
			model : 'CapsPay.model.setup.ContractUnionSchedule',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'contractUnionScheduleController/getContractUnionScheduleComboListByUnionId',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		contractUnionScheduleOccupationComboListByScheduleId : {
			model : 'CapsPay.model.setup.ContractUnionScheduleOccupation',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'contractUnionScheduleOccupationController/getContractUnionScheduleOccupationComboListByScheduleId',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		
		payFreqList : {
			fields : [ 'payFreq', 'payFreqDesc' ],
			data : [ {
				"payFreq" : "H",
				"payFreqDesc" : "Hourly"
			}, {
				"payFreq" : "D",
				"payFreqDesc" : "Daily"
			}, {
				"payFreq" : "W",
				"payFreqDesc" : "Weekly"
			}
			// ...
			]
		}
	/* declaration end */
	}
});