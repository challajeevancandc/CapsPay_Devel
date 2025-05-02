/**
 * Main's Project - Project Employees view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.project.projectemployee.ProjectEmployee', {
	extend : 'Ext.container.Container',
	xtype : 'project-projectemployee',
	title : 'Project Employees',
	requires : ['Ext.container.Container', 'Ext.grid.filters.Filters', 'CapsPay.view.mainview.project.projectemployee.ProjectEmployeeController', 'CapsPay.view.mainview.project.projectemployee.ProjectEmployeeModel', 'CapsPay.view.mainview.project.projectemployee.ProjectEmployeeForm', 'CapsPay.view.common.CustomGrid','CapsPay.view.common.CustomForm'],
	controller : 'project-projectemployee-viewctrl',
	viewModel : {
		type : 'project-projectemployee-viewmodel'
	},
	// added property to get the grid object and form xtype dynamically
	gridReference : 'projectEmployeeGrid',
	formReference : 'projectEmployeeForm',
	// End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [{
		region : 'center',
		xtype : 'customgrid',
		enableGridFilter : true,
		modelName : 'CapsPay.model.project.ProjectEmployee',
		reference : 'projectEmployeeGrid',
		selModel : {
			selType : 'checkboxmodel',
			injectCheckbox:0,
			listeners: {
				selectionchange: 'onProjectGridRecordSelect'
			}
		},
		enablePaging : {
			storeName : '{projectEmployeesList}'
		},

		columns : [{
			xtype : 'rownumberer',
			width : 40
		}, {
			text : 'Project Employee Id',
			hidden : true,
			minWidth : 100,
			dataIndex : 'projectEmployeeId',
			flex : 1
		}, {
			text : 'Update Count',
			minWidth : 200,
			hidden : true,
			dataIndex : 'updateCount',
			flex : 1
		}, {
			text : 'Last Name',
			minWidth : 250,
			dataIndex : 'lastName',
			filterField : true,
			flex : 1
		}, {
			text : 'First Name',
			minWidth : 180,
			dataIndex : 'firstName',
			filterField : true,
			flex : 1,
		}, {
			text : 'SSN',
			minWidth : 80,
			dataIndex : 'ssn',
			filterField : true,
			flex : 1
		}, {
			text : 'Union Id',
			minWidth : 80,
			dataIndex : 'unionId',
			filterField : true,
			flex : 1
		}, {
			text : 'Schedule Code',
			minWidth : 120,
			dataIndex : 'scheduleCode',
			filterField : true,
			flex : 1
		}, {
			text : 'Project Id',
			minWidth : 50,
			hidden : true,
			dataIndex : 'projectId',
			flex : 1
		}, {
			text : 'Employee Id',
			minWidth : 50,
			hidden : true,
			dataIndex : 'clientEmployeeId',
			flex : 1
		}, {
			text : 'Contract Id',
			minWidth : 50,
			hidden : true,
			dataIndex : 'contractId',
			flex : 1
		}, {
			text : 'Contract Union Id',
			minWidth : 50,
			hidden : true,
			dataIndex : 'contractUnionId',
			flex : 1
		}, {
			text : 'Hire Location Id',
			minWidth : 100,
			hidden : true,
			dataIndex : 'hireLocationId',
			flex : 1
		}, {
			text : 'Schedule Id',
			minWidth : 50,
			hidden : true,
			dataIndex : 'contractUnionScheduleId',
			flex : 1
		}, {
			text : 'Wcomp Type Code',
			minWidth : 100,
			hidden : true,
			dataIndex : 'workersCompensationType',
			flex : 1
		}, {
			text : 'On Producer Week',
			minWidth : 50,
			hidden : true,
			dataIndex : 'isOnProducerWeek',
			flex : 1
		}, {
			text : 'Overtime Exempt',
			minWidth : 50,
			hidden : true,
			dataIndex : 'isOvertimeExempt',
			flex : 1
		}, {
			text : 'Restrict To 8 Per Day',
			minWidth : 80,
			hidden : true,
			dataIndex : 'isRestrictTo8PerDay',
			flex : 1
		}, {
			text : 'OccUpdateCount',
			minWidth : 50,
			hidden : true,
			dataIndex : 'occUpdateCount',
			flex : 1
		}, {
			text : 'Occupation Id',
			minWidth : 50,
			hidden : true,
			dataIndex : 'occupationId',
			flex : 1
		}, {
			text : 'Effective Date',
			minWidth : 70,
			hidden : true,
			dataIndex : 'effectiveDate',
			flex : 1
		}, {
			text : 'Occ Code',
			minWidth : 200,
			dataIndex : 'occupationCode',
			filterField : true,
			flex : 1
		}, {
			text : 'Schedule Occupation Id',
			minWidth : 50,
			hidden : true,
			dataIndex : 'contractUnionScheduleOccupationId',
			flex : 1
		}, {
			text : 'Pay Rate',
			minWidth : 140,
			hidden : true,
			dataIndex : 'payRate',
			flex : 1
		}, {
			text : 'Rate Units',
			minWidth : 50,
			hidden : true,
			dataIndex : 'rateUnits',
			flex : 1
		}, {
			text : 'Hourly Pay Rate',
			minWidth : 120,
			hidden : true,
			dataIndex : 'hourlyPayRate',
			flex : 1
		}, {
			text : 'Hourly Ot Rate',
			minWidth : 120,
			hidden : true,
			dataIndex : 'hourlyOtRate',
			flex : 1
		}, {
			text : 'Min Call Hrs',
			minWidth : 70,
			hidden : true,
			dataIndex : 'minimumCallHours',
			flex : 1
		}, {
			text : 'Guarantee Days',
			minWidth : 70,
			hidden : true,
			dataIndex : 'guaranteeDays',
			flex : 1
		}, {
			text : 'Guarantee Hours',
			minWidth : 70,
			hidden : true,
			dataIndex : 'guaranteeHours',
			flex : 1
		}, {
			text : 'Tk1 Default',
			minWidth : 80,
			hidden : true,
			reference : 'tk1DefaultColumn',
			dataIndex : 'tk1Default',
			flex : 1
		}, {
			text : 'Tk2 Default',
			minWidth : 80,
			hidden : true,
			reference : 'tk2DefaultColumn',
			dataIndex : 'tk2Default',
			flex : 1
		}, {
			text : 'Tk3 Default',
			minWidth : 80,
			hidden : true,
			reference : 'tk3DefaultColumn',
			dataIndex : 'tk3Default',
			flex : 1
		}, {
			text : 'Tk4 Default',
			minWidth : 80,
			hidden : true,
			reference : 'tk4DefaultColumn',
			dataIndex : 'tk4Default',
			flex : 1
		}, {
			text : 'Tk5 Default',
			minWidth : 80,
			hidden : true,
			reference : 'tk5DefaultColumn',
			dataIndex : 'tk5Default',
			flex : 1,
		}, {
			text : 'Tk6 Default',
			minWidth : 80,
			hidden : true,
			reference : 'tk6DefaultColumn',
			dataIndex : 'tk6Default',
			flex : 1,
		}, {
			text : 'Tk7 Default',
			minWidth : 80,
			hidden : true,
			reference : 'tk7DefaultColumn',
			dataIndex : 'tk7Default',
			flex : 1,
		}, {
			text : 'Tk8 Default',
			minWidth : 80,
			hidden : true,
			reference : 'tk8DefaultColumn',
			dataIndex : 'tk8Default',
			flex : 1,
		}, {
			text : 'Tk9 Default',
			minWidth : 80,
			hidden : true,
			reference : 'tk9DefaultColumn',
			dataIndex : 'tk9Default',
			flex : 1,
		}, {
			text : 'Tk10 Default',
			minWidth : 80,
			hidden : true,
			reference : 'tk10DefaultColumn',
			dataIndex : 'tk10Default',
			flex : 1,
		}, {
			text : 'AllowPayBelowScale',
			minWidth : 50,
			hidden : true,
			dataIndex : 'isAllowPayBelowScale',
			flex : 1,
		}, {
			text : 'PayExpSepCheck',
			minWidth : 50,
			hidden : true,
			dataIndex : 'isPayExpenseSepCheck',
			flex : 1,
		}, {
			text : 'AmDept',
			minWidth : 40,
			hidden : true,
			dataIndex : 'amDepartment',
			flex : 1,
		}, {
			text : 'PayPremiumOT',
			minWidth : 50,
			hidden : true,
			dataIndex : 'payPremiumOT',
			flex : 1,
		}, {
			text : 'PayPremiumOTBasedOn',
			minWidth : 80,
			hidden : true,
			dataIndex : 'payPremiumOTBasedOn',
			flex : 1,
		}, {
			text : 'Prod Fee',
			minWidth : 40,
			hidden : true,
			dataIndex : 'prodFee',
			flex : 1,
		}, {
			text : 'Prod Fee Cap',
			minWidth : 50,
			hidden : true,
			dataIndex : 'prodFeeCap',
			flex : 1,
		}, {
			text : 'Prod Fee Units',
			minWidth : 60,
			hidden : true,
			dataIndex : 'prodFeeUnits',
			flex : 1,
		}, {
			text : 'Distant Pay Rate',
			minWidth : 100,
			hidden : true,
			dataIndex : 'distantPayRate',
			flex : 1,
		}, {
			text : 'Distant Hourly Pay Rate',
			minWidth : 120,
			hidden : true,
			dataIndex : 'distantHourlyPayRate',
			flex : 1,
		}, {
			text : 'Distant Hourly Ot Rate',
			minWidth : 120,
			hidden : true,
			dataIndex : 'distantHourlyOtRate',
			flex : 1,
		}, {
			text : 'DistantPayPremiumOT BasedOn',
			minWidth : 120,
			hidden : true,
			dataIndex : 'distantPayPremiumOTBasedOn',
			flex : 1,
		}, {
			text : 'Distant Guarantee Days',
			minWidth : 100,
			hidden : true,
			dataIndex : 'distantGuaranteeDays',
			flex : 1,
		}, {
			text : 'Distant Guarantee Hours',
			minWidth : 100,
			hidden : true,
			dataIndex : 'distantGuaranteeHours',
			flex : 1,
		}, {
			text : 'Distant Prod Fee',
			minWidth : 80,
			hidden : true,
			dataIndex : 'distantProdFee',
			flex : 1,
		}, {
			text : 'Distant Prod Fee Cap',
			minWidth : 90,
			hidden : true,
			dataIndex : 'distantProdFeeCap',
			flex : 1,
		}, {
			text : 'Distant Tk1 Default',
			minWidth : 120,
			hidden : true,
			reference : 'distantTk1DefaultColumn',
			dataIndex : 'distantTk1Default',
			flex : 1,
		}, {
			text : 'Distant Tk2 Default',
			minWidth : 120,
			hidden : true,
			reference : 'distantTk2DefaultColumn',
			dataIndex : 'distantTk2Default',
			flex : 1,
		}, {
			text : 'Distant Tk3 Default',
			minWidth : 120,
			hidden : true,
			reference : 'distantTk3DefaultColumn',
			dataIndex : 'distantTk3Default',
			flex : 1,
		}, {
			text : 'Distant Tk4 Default',
			minWidth : 120,
			hidden : true,
			reference : 'distantTk4DefaultColumn',
			dataIndex : 'distantTk4Default',
			flex : 1,
		}, {
			text : 'Distant Tk5 Default',
			minWidth : 120,
			hidden : true,
			reference : 'distantTk5DefaultColumn',
			dataIndex : 'distantTk5Default',
			flex : 1,
		}, {
			text : 'Distant Tk6 Default',
			minWidth : 120,
			hidden : true,
			reference : 'distantTk6DefaultColumn',
			dataIndex : 'distantTk6Default',
			flex : 1,
		}, {
			text : 'Distant Tk7 Default',
			minWidth : 120,
			hidden : true,
			reference : 'distantTk7DefaultColumn',
			dataIndex : 'distantTk7Default',
			flex : 1,
		}, {
			text : 'Distant Tk8 Default',
			minWidth : 120,
			hidden : true,
			reference : 'distantTk8DefaultColumn',
			dataIndex : 'distantTk8Default',
			flex : 1,
		}, {
			text : 'Distant Tk9 Default',
			minWidth : 120,
			hidden : true,
			reference : 'distantTk9DefaultColumn',
			dataIndex : 'distantTk9Default',
			flex : 1,
		}, {
			text : 'Distant Tk10 Default',
			minWidth : 120,
			hidden : true,
			reference : 'distantTk10DefaultColumn',
			dataIndex : 'distantTk10Default',
			flex : 1,
		}, {
			text : 'Card Number',
			minWidth : 80,
			hidden : true,
			dataIndex : 'cardNumber',
			flex : 1,
		}, {
			text : 'Active',
			minWidth : 50,
			hidden : true,
			dataIndex : 'isActive',
			reference: 'isActiveColumn',
			filterField: true,
			flex : 1
		},{
			text : 'Notes',
			minWidth : 50,
			hidden : true,
			dataIndex : 'notes',
			flex : 1,
		},{
			text : 'Employee Type',
			minWidth : 180,
			dataIndex : 'employeeType',
			filterField : true,
			flex : 1,
		},{
			text : 'Corporation Name',
			minWidth : 180,
			dataIndex : 'corporationName',
			filterField : true,
			flex : 1
		}],
		bind : {
			store : '{projectEmployeesList}'
		},
		flex : 1,
		listeners : {
			headerclick : 'onSelectedAllPEmployeeCheckBox'
		}
	}, {
		xtype : 'project-projectemployeeform',
		region : 'south',
		url : 'projectEmployeeController/saveOrUpdateProjectEmployee',
		flex : 3,
		maxHeight : 450,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		isCopyBtn : false,
		permissionType : 'EmProjectEmployee',
		reference : 'projectEmployeeForm'
	}],
	listeners : {
		afterrender : 'onProjectEmployeeViewRender'
	}
});