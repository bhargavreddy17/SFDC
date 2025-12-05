/**
* @author       Ivan Klyuchevv
* @date         29/09/2021
* @description  Unit test for Utils. 
*/
@isTest
private class UtilsTest {
    @isTest
    private static void testUtils(){
       
       Utils.sendEmail('test', new List<String> {'test@mail.com'}, 'test', 'test');
    }
}