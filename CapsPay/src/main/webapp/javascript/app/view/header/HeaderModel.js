/**
 * This class is the view model for the header section view of the application.
 */
Ext.define('CapsPay.view.header.HeaderModel', {
    extend: 'Ext.app.ViewModel',
    requires:['CapsPay.model.eor.Eor','CapsPay.model.client.Clients','CapsPay.model.project.Batches','CapsPay.model.client.Projects'],
    alias: 'viewmodel.headerviewmodel',
	stores:{
		/*Header section combo  store declaration*/
		/*EOR store declaration*/
		eorComboList:{
			model:'CapsPay.model.eor.Eor',
			 autoLoad: true,
			 proxy: {
		            type: 'ajax',
		            url:'eorController/getEorComboList',
		            reader: {
		                type: 'json',
		                rootProperty: ''
		            }
		        },
		        listeners:{
		        	load:'setDefaultEorValue'
		        }
		},
		clientComboList : {
			model : 'CapsPay.model.client.Clients',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'clientController/clientHeaderComboDtoList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		projectComboList:{
			model:'CapsPay.model.client.Projects',
//			fields : [{   name : 'projectId',
//							type : 'int'
//						},
//						{
//							name : 'projectName',
//							type : 'string'
//						},
//						{
//							name : 'trackingKeySetId',
//							type : 'int'
//						},
//						{
//							name : 'contractType',
//							type : 'string'
//						},
//						{
//							name : 'clientId',
//							type : 'int'
//						},
//						{
//							name : 'deleted',
//							type : 'int'
//						},
//						{
//							name : 'updateCount',
//							type : 'int'
//						},
//						{
//							name : 'updateUser',
//							type : 'int'
//						},{
//							name : 'isCfwtExempt',
//							type : 'int'
//						}],
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'projectController/getProjectHeaderComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		batchTypeComboList:{
			model:'CapsPay.model.ComboModel',
				data : [{
					id : '0', name : 'All Batches'
				},{
					id : '1', name : 'Open Batches'
				}]
		},
		batchComboList:{
			//model:'CapsPay.model.project.Batches',
			fields : [{name : 'batchId',type : 'int'},
			          {name : 'projectId' ,type : 'int'},
			          {name : 'batchType',type : 'string'},
			          {name : 'eorId',type : 'int'},
			          {name : 'batchDescription',type : 'string'},
			          {name : 'deleted',type : 'int'},
			          {name : 'updateCount',type : 'int'},
			          {name : 'updateUser',type : 'int'}],
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'batchController/getBatchHeaderComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
		
		,
		batchDetailByBatchNumber : {
			//model:'CapsPay.model.project.Batches',
			fields : [{name : 'clientId',type : 'int'},
			          {name : 'clientName' ,type : 'string'},
			          {name : 'projectId',type : 'int'},
			          {name : 'batchId',type : 'int'},
			          {name : 'eorId',type : 'int'},
			          {name : 'batchType', type : 'string'},
			          {name : 'batchDescription', type : 'string'},
			          {name : 'deleted',type : 'int'},
			          {name : 'updateCount',type : 'int'},
			          {name : 'updateUser',type : 'int'}],
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'batchController/getBatchHeaderComboByBatchNumber',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
		
		,
		currentClientDetailByClientId : {
			//model:'CapsPay.model.project.Batches',
			fields : [{name : 'clientId',type : 'int'},{name : 'clientName',type : 'string'}
			,
			          {name : 'clientType',type : 'string'},{name : 'trackingKeySetId',type : 'int'}//,
			        /*  {name : 'wcomp_type_code',type :'string'},{name : 'amDept',type  : 'string'},
	               	{name : 'userIdPrefix',type : 'string'},{name : 'timeCardSow',type : 'string'},
	               	{name : 'waiveMp',type : 'int'},{name : 'ignorePremiumOt',type : 'int'},
	               	{name : 'calcFringes',type : 'int'},{name : 'calcTaxes',type : 'int'},
	               	{name : 'allowClientUse',type : 'int'},{name : 'projectSpecialRule',type : 'string'},
	               	{name : 'amCustomerNum',type : 'string'},{name : 'clientCoordinatorEmail',type : 'string'},
	               	{name : 'clientParentId', type : 'int'},
	               	{name : 'producersWeekSow', type : 'string'},{name : 'includeGoldHrsInWeeklyGty', type : 'int'},
	            	{name : 'useCostcodeMapping', type : 'int'},{name : 'hideGrossFromProjectUser', type : 'int'},
	            	{name : 'startOfProducersWeek', type : 'date'},{name : 'unlockCommercialOccPayRates', type : 'int'},
	            	{name : 'eorId', type : 'int'},{name : 'clientBillingPoolId', type : 'int'},
	            	{name : 'reportGroupId', type : 'int'},{name : 'diskFormatId', type : 'int'},
	            	{name : 'costGroupId', type : 'int'},{name : 'productLineId', type : 'int'},
	            	{name : 'wcGroupId', type : 'int'},{name : 'homeVenue', type : 'string'},
	            	{name : 'isAutoTimecardRefresh', type : 'int'},{name : 'isUseShowMaint', type : 'int'},
	            	{name : 'isSendCheckToClient', type : 'int'},{name : 'checkStubDetail', type : 'string'},
	            	{name : 'isNoBillingCutoffs', type : 'int'},{name : 'IS_CALC_FLAT_PERCENT', type : 'int'},
	            	{name : 'isAllowEmployeePunch', type : 'int'},{name : 'isForceSuiOnRes', type : 'int'},
	            	{name : 'isForceWcOnRes', type : 'int'},{name : 'isForceNoFringeCalc', type : 'int'},
	            	{name : 'isNoBillFutaCr', type : 'int'},{name : 'isActive', type : 'int'},
	            	{name : 'externalClientId', type : 'string'},{name : 'externalClientIdLen', type : 'string'},
	            	{name : 'creditLimit', type : 'float'},,{name : 'creditTerms', type : 'string'},
	            	{name : 'createDate', type : 'date'},{name : 'startOfWorkPeriod', type : 'date'},
	            	{name : 'deleted', type : 'int'},{name : 'updateCount', type : 'int'},
	            	{name : 'userId', type : 'string'},{name : 'updateDatetime', type : 'date'},
	            	{name : 'projectCount', type : 'int'},{name : 'wageBasePerClient', type : 'int'},
	            	{name : 'fienNumber', type : 'string'},{name : 'invoiceGroupCount', type : 'int'},{name : 'isSickTimeAccrual', type : 'int'}
	            	,{name : 'isEgnyte', type : 'int'}*/
	            	
	            	
	            	],
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'clientsController/getCurrentClientDetailByClientId',
				reader : {
					type : 'array'
				}
			}
		}
		
		,
		
		currentProjectDetailList :  {
			type : 'array',
			//model:'CapsPay.model.project.Batches',
		/*	fields :  [{name : 'projectId'},{name : 'projectName'},{name : 'description'},{name : 'contractType'},
			           {name : 'budget'},{name : 'allowWalkingMeals'},
                    	{name : 'waiveMp'},{name : 'isNoBillingCutoffs'},
                    	{name : 'isEmailReportstoClient'},{name : 'isZipReports'},
                    	{name : 'isSendCheckToClient'},{name : 'checkStubDetail'},
                    	{name : 'optionToWaiveMp'},{name : 'jobNumber'},
                     	{name : 'useFrenchHours'},{name : 'ignorePremiumOt'},
                     	{name : 'forceZeroScale'},{name : 'isActive'},
                     	{name : 'contactName'},{name : 'contactEmail'},
                     	{name : 'contactPhone'},{name : 'startOfProducersWeek'},
                     	{name : 'amJobNumber'},{name : 'trackingKeySetId'},
                     	{name : 'clientId'},{name : 'unionJurisdictionId'},
                     	{name : 'wcompTypeCode'},{name : 'allowPayBelowScale'},
                     	{name : 'amDept'},{name : 'workZone'},
                     	{name : 'defaultOnProd'},{name : 'defaultTimeIn'},
                     	{name : 'defaultTimeM1Out'},{name : 'defaultTimeM1In'},
                     	{name : 'defaultTimeOut'},{name : 'tk1Val'},
                     	{name : 'tk2Val'},{name : 'tk3Val'},
                     	{name : 'tk4Val'},{name : 'tk5Val'},
                     	{name : 'tk1Name'},,{name : 'tk1Allow'},
                     	{name : 'tk2Name'},{name : 'tk2Allow'},
                     	{name : 'tk3Name'},{name : 'tk3Allow'},
                     	{name : 'tk4Name'},{name : 'tk4Allow'},
                     	{name : 'tk5Name'},
                     	{name : 'tk5Allow'},{name : 'projectCategory'},
                     	{name : 'projectSpecialRule'},{name : 'projectUserId'},
                     	{name : 'locationId'},{name : 'useCostcodeMapping'},
                     	{name : 'travelAtOtPremRate'},{name : 'deleted'},{name : 'updateCount'},
                     	{name : 'updateDatetime'},{name : 'updateUser'},{name : 'reportGroupId'}
                     	],*/
			fields : [{name: 'projectId'}],
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'projectController/getCurrentProjectDetailByProjectId',
				reader : {
					type : 'array'
				}
			}
		}
		
		/*,
		currentClientDetailList:{
			//model:'CapsPay.model.project.Batches',
			fields : [{name : 'batchId'},{name : 'projectId'},{name : 'batchType'},{name : 'eorId'},{name : 'batchDescription'},
			          {name : 'deleted'},{name : 'updateCount'},{name : 'updateUser'}],
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'batchController/getBatchHeaderComboList',
				reader : {
					type : 'array'
				}
			}
		},
		currentTrackingSetDetailList:{
			//model:'CapsPay.model.project.Batches',
			fields : [{name : 'batchId'},{name : 'projectId'},{name : 'batchType'},{name : 'eorId'},{name : 'batchDescription'},
			          {name : 'deleted'},{name : 'updateCount'},{name : 'updateUser'}],
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'batchController/getBatchHeaderComboList',
				reader : {
					type : 'array'
				}
			}
		}*/
		/*declaration end*/
	}
    //TODO - add data, formulas and/or methods to support your view
});