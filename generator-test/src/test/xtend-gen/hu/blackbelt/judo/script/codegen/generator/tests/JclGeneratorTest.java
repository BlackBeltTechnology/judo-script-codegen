package hu.blackbelt.judo.script.codegen.generator.tests;

import hu.blackbelt.judo.meta.expression.TypeName;
import hu.blackbelt.judo.meta.expression.support.ExpressionModelResourceSupport;
import hu.blackbelt.judo.meta.expression.util.builder.ExpressionBuilders;
import hu.blackbelt.judo.meta.expression.variable.util.builder.VariableBuilders;
import hu.blackbelt.judo.meta.script.Script;
import hu.blackbelt.judo.meta.script.ScriptDeclaration;
import hu.blackbelt.judo.meta.script.util.builder.ScriptBuilders;
import hu.blackbelt.judo.script.codegen.generator.Script2JavaGenerator;
import org.eclipse.emf.ecore.resource.Resource;
import org.eclipse.xtext.xbase.lib.InputOutput;
import org.junit.jupiter.api.Test;

@SuppressWarnings("all")
public class JclGeneratorTest {
  private Resource asmResource;
  
  private Resource measureResource;
  
  private ExpressionModelResourceSupport expressionModelResourceSupport;
  
  @Test
  public void test() {
    Script2JavaGenerator generator = new Script2JavaGenerator();
    final TypeName typeName = ExpressionBuilders.newTypeNameBuilder().withName("integer").withNamespace("model::types").build();
    ScriptDeclaration statement = ScriptBuilders.newScriptDeclarationBuilder().withVariable(
      VariableBuilders.newIntegerVariableBuilder().withName("i").withTypeName(typeName).build()).build();
    Script script = ScriptBuilders.newScriptBuilder().withBlocks(ScriptBuilders.newScriptBlockBuilder().withStatements(statement).build()).build();
    InputOutput.<CharSequence>print(generator.generate(script));
  }
}
