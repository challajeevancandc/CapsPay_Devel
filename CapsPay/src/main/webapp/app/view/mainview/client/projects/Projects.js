/**
 * Main's client - Projects view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.client.projects.Projects', {
	extend : 'Ext.form.Panel',
	xtype : 'client-projects',
	title : 'Projects',
	requires : [ 'Ext.container.Container', 'Ext.grid.filters.Filters',
			'CapsPay.view.mainview.client.projects.ProjectsModel',
			'CapsPay.view.mainview.client.projects.ProjectsController',
			'CapsPay.view.mainview.client.projects.ProjectsForm',
			'CapsPay.view.common.CustomGrid'],
	controller : 'client-projects-viewctrl',
	viewModel : {
		type : 'client-projects-viewmodel'
	},
	// added property to get the grid object and form dynamically
	gridReference : 'projectsGrid',
	formReference : 'projectsForm',
	// End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		xtype : 'customgrid',
		enableGridFilter : true,
		modelName : 'CapsPay.model.client.Projects',
		enablePaging: {storeName : '{projectsList}'},
		region : 'center',
		reference : 'projectsGrid',

		columns : [ {
			xtype : 'rownumberer',
			minWidth : 40
		}, {
			text : 'Project Id',
			dataIndex : 'projectId',
			minWidth : 100,
			// flex : 1,
			hidden : true
		}, {
			text : 'Client Id',
			dataIndex : 'clientId',
			minWidth : 100,
			// flex : 1,
			hidden : true
		}, {
			text : 'Update Count',
			dataIndex : 'updateCount',
			minWidth : 100,
			// flex : 1,
			hidden : true
		}, {
			text : 'Project Name',
			dataIndex : 'projectName',
			minWidth : 250,
			flex : 1,
			filterField : true
		}, {
			text : 'Description',
			dataIndex : 'description',
			minWidth : 100,
			flex : 1,
			filterField : true
		}, {
			text : 'Project Type',
			dataIndex : 'contractType',
			minWidth : 100,
			flex : 1,
			filterField : true
		}, {
			text : 'PM Logon', // add verification active r inactive
			dataIndex : 'isActive',
			minWidth : 100,
			filterField:{
				xtype:'combobox',
				store : [
					['=0', '0'],
					['=1', '1']
				]
			}
		// flex : 1,
		},{
			text : 'Contact Name',
			dataIndex : 'contactName',
			minWidth : 250,
			filterField : true
		// flex : 1,
		}, {
			text : 'Batches',
			dataIndex : 'numberOfBatches',
			minWidth : 100,
			filterField : true
		// flex : 1,
		}, {
			text : 'Budget',
			dataIndex : 'budget',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Allow Walking Meals',
			dataIndex : 'isAllowWalkingMeals',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Waive Mp',
			dataIndex : 'isWaiveMP',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'No Billing Cutoffs',
			dataIndex : 'isNoBillingCutOffs',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Email Reports To Client',
			dataIndex : 'isEmailReportsToClient',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Send Check To Client',
			dataIndex : 'isSendCheckToClient',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Zip Reports',
			dataIndex : 'isZipReports',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Check Stub Detail',
			dataIndex : 'checkStubDetail',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Use French Hours',
			dataIndex : 'isUseFrenchHours',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Ignore Premium Ot',
			dataIndex : 'isIgnorePremiumOT',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Force Zero Scale',
			dataIndex : 'isForceZeroScale',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Contact Email',
			dataIndex : 'contactEmail',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Contact Phone',
			dataIndex : 'contactPhone',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Start Of Producers Week',
			dataIndex : 'startOfProducersWeek',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Am Job Num',
			dataIndex : 'amJobNumber',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Tracking Key Set Id',
			dataIndex : 'trackingKeySetId',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Union Jurisdiction Id',
			dataIndex : 'hireLocationId',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Wcomp Type Code',
			dataIndex : 'workersCompensationTypeCode',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'AllowPayBelowScale',
			dataIndex : 'isAllowPayBelowScale',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Department Id',
			dataIndex : 'departmentId',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'AmDept',
			dataIndex : 'amDepartment',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Project UserId',
			dataIndex : 'projectUserId',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Option To Waive Mp',
			dataIndex : 'isOptionToWaiveMP',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Job Number',
			dataIndex : 'jobNumber',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Location Id 1',
			dataIndex : 'locationId1',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Location Id 2',
			dataIndex : 'locationId2',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Location Id 3',
			dataIndex : 'locationId3',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Location Id 4',
			dataIndex : 'locationId4',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'ProjectLocation Id 1',
			dataIndex : 'projectLocationId1',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'ProjectLocation Id 2',
			dataIndex : 'projectLocationId2',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'ProjectLocation Id 3',
			dataIndex : 'projectLocationId3',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'ProjectLocation Id 4',
			dataIndex : 'projectLocationId4',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'LocationState1',
			dataIndex : 'locationState1',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'LocationState2',
			dataIndex : 'locationState2',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'LocationState3',
			dataIndex : 'locationState3',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'LocationState4',
			dataIndex : 'locationState4',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'LocationZip1',
			dataIndex : 'locationZip1',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'LocationZip2',
			dataIndex : 'locationZip2',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'LocationZip3',
			dataIndex : 'locationZip3',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'LocationZip4',
			dataIndex : 'locationZip4',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'LocationGeocode1',
			dataIndex : 'locationGeocode1',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'LocationGeocode2',
			dataIndex : 'locationGeocode2',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'LocationGeocode3',
			dataIndex : 'locationGeocode3',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'LocationGeocode4',
			dataIndex : 'locationGeocode4',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'PLUpdateCount1',
			dataIndex : '',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'PLUpdateCount2',
			dataIndex : '',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'PLUpdateCount3',
			dataIndex : '',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'PLUpdateCount4',
			dataIndex : '',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Default Work Zone',
			dataIndex : 'defaultWorkZone',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Category',
			dataIndex : 'projectCategory',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Special Rule',
			dataIndex : 'projectSpecialRule',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Use Costcode Mapping',
			dataIndex : 'isUseCostCodeMapping',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Travel At Ot Prem Rate',
			dataIndex : 'isTravelAtOTpremiumRate',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Default On Prod',
			dataIndex : 'isDefaultOnProd',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Time In',
			dataIndex : 'defaultTimeIn',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Meal Out',
			dataIndex : 'defaultTimeM1Out',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Meal In',
			dataIndex : 'defaultTimeM1In',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Time Out',
			dataIndex : 'defaultTimeOut',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Report Group Id',
			dataIndex : 'reportGroupId',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Principal Photo Start Date',
			dataIndex : 'principalPhotoStartDate',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Earnings Type Is Session',
			dataIndex : 'isSession',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Client/Production Job Number',
			dataIndex : 'clientProductionJobNumberId',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Client Billing Contact',
			dataIndex : 'clientBillingContactId',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Signatory Number',
			dataIndex : 'signatoryNumber',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Update User',
			dataIndex : 'updateUser',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Update Datetime',
			dataIndex : 'updateDatetime',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Tk 1 Name',
			dataIndex : 'tk1Name',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Tk 2 Name',
			dataIndex : 'tk2Name',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Tk 3 Name',
			dataIndex : 'tk3Name',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Tk 4 Name',
			dataIndex : 'tk4Name',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Tk 5 Name',
			dataIndex : 'tk5Name',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Tk 6 Name',
			dataIndex : 'tk6Name',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Tk 7 Name',
			dataIndex : 'tk7Name',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Tk 8 Name',
			dataIndex : 'tk8Name',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Tk 9 Name',
			dataIndex : 'tk9Name',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Tk 10 Name',
			dataIndex : 'tk10Name',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Tk 1 Allow',
			dataIndex : 'tk1Allow',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Tk 2 Allow',
			dataIndex : 'tk2Allow',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Tk 3 Allow',
			dataIndex : 'tk3Allow',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Tk 4 Allow',
			dataIndex : 'tk4Allow',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Tk 5 Allow',
			dataIndex : 'tk5Allow',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Tk 6 Allow',
			dataIndex : 'tk6Allow',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Tk 7 Allow',
			dataIndex : 'tk7Allow',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Tk 8 Allow',
			dataIndex : 'tk8Allow',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Tk 9 Allow',
			dataIndex : 'tk9Allow',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Tk 10 Allow',
			dataIndex : 'tk10Allow',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Tk 1 Val',
			dataIndex : 'defaultTK1Value',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Tk 2 Val',
			dataIndex : 'defaultTK2Value',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Tk 3 Val',
			dataIndex : 'defaultTK3Value',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Tk 4 Val',
			dataIndex : 'defaultTK4Value',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Tk 5 Val',
			dataIndex : 'defaultTK5Value',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Tk 6 Val',
			dataIndex : 'defaultTK6Value',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Tk 7 Val',
			dataIndex : 'defaultTK7Value',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Tk 8 Val',
			dataIndex : 'defaultTK8Value',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Tk 9 Val',
			dataIndex : 'defaultTK9Value',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Tk 10 Val',
			dataIndex : 'defaultTK10Value',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'WC Group',
			dataIndex : 'wcGroupId',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Cost Group',
			dataIndex : 'costGroupId',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'isCfwtExempt',
			dataIndex : 'isCFWTExempt',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'isSickTimeAccrual',
			dataIndex : 'isSickTimeAccrual',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'isSickTimeAccrualForClient',
			dataIndex : 'isSickTimeAccrualForClient',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}
		],
		bind : {
			store : '{projectsList}'
		},
		listeners : {
			itemdblclick : 'onProjectGridSelect'
		},
		flex : 1
//		split : true
	}, {
		xtype : 'client-projectsform',
		url : 'projectController/saveOrUpdateProject',
		region : 'south',
		flex : 2,
		maxHeight : 500,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		permissionType : 'ClProject',
		reference : 'projectsForm'
	} ]
});