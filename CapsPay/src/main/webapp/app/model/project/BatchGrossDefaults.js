Ext.define('CapsPay.model.project.BatchGrossDefaults', {
    extend: 'Ext.data.Model',
    fields : [{
        name : 'workStartDate',
        type : 'string'
    }, {
        name : 'workEndDate',
        type : 'string'
    }, {
        name : 'projectLocationId',
        type : 'int'
    }, {
        name : 'isDeleted',
        type : 'int'
    },{
        name : 'payUnits1',
        type : 'int'
    },{
        name : 'payUnits2',
        type : 'int'
    },{
        name: 'payUnits3',
        type: 'int'
    },{
        name: 'payUnits4',
        type: 'int'
    },{
       name : 'payTypeDescription1',
         type : 'string'
    },{
        name: 'payTypeDescription2',
        type: 'string'
    },{
        name: 'payTypeDescription3',
        type: 'string'
    },{
        name : 'payTypeDescription4',
        type : 'string'
    }]

})
