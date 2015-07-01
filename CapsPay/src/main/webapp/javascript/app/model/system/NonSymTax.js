/**
 * System's Non-Symmetry Tax model
 * @author svangara
 */

Ext.define('CapsPay.model.system.NonSymTax',{
	extend:'Ext.data.Model',
	fields:[
	        {name:'id'},
	        {name:'idTaxType'},
	        {name:'idTaxTypeToReplace'},
	        {name:'idEor'},
	        {name:'idClient'},
	        {name:'isAllEmployeeTypesExceptCorps'},
	        {name:'idemployeeType'},
	        {name:'effectiveDate'},
	        {name:'calcOn'},
	        {name:'calcBy'},
	        {name:'isFlat'},
	        {name:'isEorTax'},
	        {name:'isBillingTax'},
	        {name:'isExcludeClient'},
	        {name:'taxRate'},
	        
	        {name:'wageMinD'},
	        {name:'wageMinW'},
	        {name:'wageMinBw'},
	        {name:'wageMinSm'},
	        {name:'wageMinM'},
	        {name:'wageMinQ'},
	        {name:'wageMinSa'},
	        {name:'wageMinA'},
	        
	        {name:'wageBaseD'},
	        {name:'wageBaseW'},
	        {name:'wageBaseBw'},
	        {name:'wageBaseSm'},
	        {name:'wageBaseM'},
	        {name:'wageBaseQ'},
	        {name:'wageBaseSa'},
	        {name:'wageBaseA'},
	        
	        {name:'isBasedOnLocation'},
	        {name:'isCreditFWT'},
	        {name:'isReplaceOtherLocalTax'},
	        {name:'country'},
	        {name:'state'},
	        {name:'wcompTypeCode'},
	        {name:'excludeWcompTypeCode'},
	        {name:'isActive'},
	        {name:'deleted'},
	        {name:'updateCount'},
	        {name:'updateUser'},
	        {
	    		name:'updateDatetime',
	        	type: 'date', convert:function(v,record){
	        		return Ext.util.Format.date(new Date(record.data.updateDatetime),Helper.getDefaultDateTimeFormat());
	               }
	        }
	        
	        ]
	
});