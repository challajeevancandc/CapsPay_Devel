Ext.define('CapsPay.model.rules.VacationAccrualHistory', {
    extend: 'Ext.data.Model',
    fields: [{
        name:'VacationTaken',
        type:'float'
    },{
        name:'VacationAvailable',
        type:'float'
    },{
        name:'eligible',
        type:'string'
    },{
        name:'checkNumber',
        type:'string'
    },{
        name:'workedHours',
        type:'float'
    },{
        name:'vacationAccrued',
        type:'float'
    },{
        name: 'eorEmployeeId',
        type: 'int'
    },
    ]
});