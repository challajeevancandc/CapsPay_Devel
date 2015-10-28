/**
 * Main's client - Projects view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.client.projects.Projects', {
	extend : 'Ext.container.Container',
	xtype : 'client-projects',
	title : 'Locations',
	requires : [ 'Ext.container.Container',
			'CapsPay.view.mainview.client.projects.ProjectsModel',
			'CapsPay.view.mainview.client.projects.ProjectsController',
			'CapsPay.view.mainview.client.projects.ProjectsForm' ],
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
		region : 'center',
		reference : 'projectsGrid',

		columns : [ {
			xtype : 'rownumberer',
			minWidth : 40
		}, {
			text : 'Idproject',
			dataIndex : 'id',
			minWidth : 100,
			// flex : 1,
			hidden : true
		}, {
			text : 'idClient',
			dataIndex : 'idClient',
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
			dataIndex : 'projName',
			minWidth : 250
		// flex : 1,
		}, {
			text : 'Description',
			dataIndex : 'description',
			minWidth : 100,
			flex : 1
		}, {
			text : 'Project Type',
			dataIndex : 'contractType',
			minWidth : 100
		// flex : 1,
		}, {
			text : 'PM Logon', // add verification active r inactive
			dataIndex : 'isActive',
			minWidth : 100
		// flex : 1,
		},{
			text : 'Contact Name',
			dataIndex : 'contactName',
			minWidth : 250
		// flex : 1,
		}, {
			text : 'Batches',
			dataIndex : 'numBatches',
			minWidth : 100
		// flex : 1,
		}, {
			text : 'Budget',
			dataIndex : 'budget',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Allow Walking Meals',
			dataIndex : 'allowWalkingMeals',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Waive Mp',
			dataIndex : 'waiveMp',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'No Billing Cutoffs',
			dataIndex : 'isNoBillingCutoffs',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Email Reports To Client',
			dataIndex : 'isEmailReportstoClient',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Send Check To Client',
			dataIndex : 'isSendChecktoClient',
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
			dataIndex : 'useFrenchHours',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Ignore Premium Ot',
			dataIndex : 'ignorePremiumOt',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Force Zero Scale',
			dataIndex : 'forceZeroScale',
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
			dataIndex : 'amJobNum',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Idtracking Key Set',
			dataIndex : 'idtrackingKeySet',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Idunion Jurisdiction',
			dataIndex : 'idunionJurisdiction',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Wcomp Type Code',
			dataIndex : 'wcompTypeCode',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'AllowPayBelowScale',
			dataIndex : 'allowPayBelowScale',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'AmDept',
			dataIndex : 'amDept',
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
			dataIndex : 'optionToWaiveMp',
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
			text : 'IdLocation1',
			dataIndex : '',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'IdLocation2',
			dataIndex : '',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'IdLocation3',
			dataIndex : '',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'IdLocation4',
			dataIndex : '',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'IdProjectLocation1',
			dataIndex : '',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'IdProjectLocation2',
			dataIndex : '',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'IdProjectLocation3',
			dataIndex : '',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'IdProjectLocation4',
			dataIndex : '',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'LocationState1',
			dataIndex : '',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'LocationState2',
			dataIndex : '',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'LocationState3',
			dataIndex : '',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'LocationState4',
			dataIndex : '',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'LocationZip1',
			dataIndex : '',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'LocationZip2',
			dataIndex : '',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'LocationZip3',
			dataIndex : '',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'LocationZip4',
			dataIndex : '',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'LocationGeocode1',
			dataIndex : '',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'LocationGeocode2',
			dataIndex : '',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'LocationGeocode3',
			dataIndex : '',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'LocationGeocode4',
			dataIndex : '',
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
			dataIndex : 'workZone',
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
			dataIndex : 'useCostcodeMapping',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Travel At Ot Prem Rate',
			dataIndex : 'travelAtOtPremRate',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Default On Prod',
			dataIndex : 'defaultOnProd',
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
			text : 'ID Report Group',
			dataIndex : 'idReportGroup',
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
			dataIndex : 'idclientProdJobNum',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Client Billing Contact',
			dataIndex : 'idClientBillingContact',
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
			dataIndex : 'tk1Val',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Tk 2 Val',
			dataIndex : 'tk2Val',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Tk 3 Val',
			dataIndex : 'tk3Val',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Tk 4 Val',
			dataIndex : 'tk4Val',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Tk 5 Val',
			dataIndex : 'tk5Val',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Tk 6 Val',
			dataIndex : 'tk6Val',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Tk 7 Val',
			dataIndex : 'tk7Val',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Tk 8 Val',
			dataIndex : 'tk8Val',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Tk 9 Val',
			dataIndex : 'tk9Val',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Tk 10 Val',
			dataIndex : 'tk10Val',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'WC Group',
			dataIndex : 'idWcGroup',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'Cost Group',
			dataIndex : 'idcostGroup',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}, {
			text : 'isCfwtExempt',
			dataIndex : 'isCfwtExempt',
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
			dataIndex : '',
			minWidth : 100,
			hidden : true
		// flex : 1,
		}
		// ,{
		// text : 'isVacationAccrual',
		// dataIndex : '',
		// minWidth : 100,
		// hidden : true
		// // flex : 1,
		// }
		],
		bind : {
			store : '{projectsList}'
		},
		flex : 1,
		split : true
	}, {
		xtype : 'client-projectsform',
		url : '',
		region : 'south',
		flex : 1,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		reference : 'projectsForm'
	} ]
});