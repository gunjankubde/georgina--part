/**
 * @description       : Constants for MP_COM_SendBetterEmail
 * @author            : Mohith
 * @group             :
 * @last modified on  : 04-01-2024
 * @last modified by  : MuniPaaS Corporation
 * Modifications Log
 * Ver   Date         Author         Modification
 * 1.0   02-06-2021   Jack D. Pond   Added DEFAULT_TREAT_TARGET_OBJECT_AS_RECIPIENT
 **/
public inherited sharing class MP_COM_SendBetterEmailConstant {
  public static String getOrganization() {
    return [SELECT LanguageLocaleKey FROM Organization LIMIT 1]
    .LanguageLocaleKey;
  }

  public static final String MASSEMAIL = 'massEmail';

  public static final String LANGUAGE_EQUAL = 'Language="';

  public static final String DOUBLE_QUOTE = '"';

  public static final Boolean DEFAULT_TREAT_TARGET_OBJECT_AS_RECIPIENT = true;
}