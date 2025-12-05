@isTest
public class OppQuoteCalcCntrl_Test {
    @isTest(SeeAllData=True)
    static void OppQuoteCalcTest(){
        Test.startTest();
        
       //For PRODUCTION
        OppQuoteCalcCntrl.getMasterItemPriceHistory('a1j2E00000FiWzjQAF');
        
        //Test for 'PC - Laptop'
        OppQuoteCalcCntrl.getAttributePriceHistory('a1X2E000003I2NQUA0'
                                                   ,'a1j2E00000CVxerQAD'
													,''
													,''	
                                                   ,'a1y2E00000A9gIBQAZ' // and CPU Id from CPU Model Object
                                                   ,''
                                                   ,''
                                                   ,''
													,''
                                                   ,''
                                                   ,''
                                                   ,''
       );

        
        //Test for 'Component - Hard Drive'
        OppQuoteCalcCntrl.getAttributePriceHistory('a1X2E000003I2MxUAK'
                                                   ,'a1j2E00000CVxThQAL'
                                                   ,''
                                                   ,''
                                                   ,''
													,''
													,''
													,''
                                                   ,''
                                                   ,'210'
                                                   ,'8'
                                                   ,'Fibre Channel'
       );
        //Test for 'Component - Memory'
        OppQuoteCalcCntrl.getAttributePriceHistory('a1X2E000003I2MyUAK'
                                                   ,'a1j2E00000CVxpDQAT'
                                                   ,''
                                                   ,''
                                                   ,''
													,''
													,'210'
													,'8'
                                                   ,'DDR4'
                                                   ,''
                                                   ,''
                                                   ,''
       );

        
        OppQuoteCalcCntrl.getCategoryConfigInfo('a1X2E000003I2MyUAK');
   /*
         
    // For Sandbox am
        OppQuoteCalcCntrl.getMasterItemPriceHistory('a1j2h000000S9dcAAC');
        
        //Test for 'PC - Laptop'
        OppQuoteCalcCntrl.getAttributePriceHistory('a1X2h000000Afu1EAC'
                                                   ,'a1j2h000000S3V0AAK'
                                                   ,''
                                                   ,''
                                                   ,'a1y2h000000Dc2iAAC'
                                                   ,''
                                                   ,''
                                                   ,''
                                                   ,''
                                                   ,''
                                                   ,''
                                                   ,''
       ); 

        
        //Test for 'Component - Hard Drive'
        OppQuoteCalcCntrl.getAttributePriceHistory('a1X2h000000AftkEAC'
                                                   ,'a1j2h0000001nqGAAQ'
                                                   ,''
                                                   ,''
                                                   ,''
                                                   ,''
                                                   ,''
                                                   ,''
                                                   ,''
                                                   ,'210'
                                                   ,'8'
                                                   ,'Fibre Channel'
       );
        //Test for 'Component - Memory'
        OppQuoteCalcCntrl.getAttributePriceHistory('a1X2h000000AftXEAS'
                                                   ,'a1j2h0000001qcvAAA'
                                                   ,''
                                                   ,''
                                                   ,''
                                                   ,''
                                                   ,'210'
                                                   ,'8'
                                                   ,'DDR4'
                                                   ,''
                                                   ,''
                                                   ,''
       );

        
        OppQuoteCalcCntrl.getCategoryConfigInfo('a1X2h000000Afu1EAC');
 
  /*
 // For Lm partial
 OppQuoteCalcCntrl.getMasterItemPriceHistory('a1j2E00000EoxErQAJ');
        //Test for 'PC - Laptop'
        OppQuoteCalcCntrl.getAttributePriceHistory('a1X2E000003I2NQUA0'
                                                   ,''
                                                   ,'a1y11000004WWyAAAW'
                                                   ,''
                                                   ,''
                                                   ,''
                                                   ,''
                                                   ,''
                                                   ,''
       );
                //Test for 'Component - Hard Drive'
        OppQuoteCalcCntrl.getAttributePriceHistory('a1X2E000003I2MxUAK'
                                                   ,''
                                                   ,''
                                                   ,''
                                                   ,''
                                                   ,''
                                                   ,''
                                                   ,''
                                                   ,''
                                                   ,''
                                                   ,''
                                                   ,'Fibre Channel'
       );
        //Test for 'Component - Memory'
        OppQuoteCalcCntrl.getAttributePriceHistory('a1X2E000003I2MyUAK'
                                                   ,''
                                                   ,''
                                                   ,''
                                                   ,''
                                                   ,''
                                                   ,''
                                                   ,''
                                                   ,'DDR4'
                                                   ,''
                                                   ,''
                                                   ,''
       );
        
         OppQuoteCalcCntrl.getCategoryConfigInfo('a1X2E000003I2MyUAK');
*/
        Test.stopTest();
        
    }

}