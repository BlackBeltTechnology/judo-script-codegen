package hu.blackbelt.judo.script.codegen.generator

import hu.blackbelt.judo.meta.script.Script
import java.util.UUID
import hu.blackbelt.judo.meta.script.ScriptStatement
import hu.blackbelt.judo.meta.script.ScriptDeclaration
import hu.blackbelt.judo.meta.expression.variable.Variable
import java.util.Arrays
import hu.blackbelt.judo.meta.expression.variable.TypedVariable

class Script2JavaGenerator {
	
	def generateClassName() {
		'''Script_«UUID.randomUUID.toString.replaceAll("-","")»'''
	}
	
	def generate(Script script) {
	    val block = script.blocks.get(0)
		'''
        public class «generateClassName» {

            public void execute() {
                «FOR statement : block.statements»
                    // «statement.toString»
                    «statement.generateStatement»;
                «ENDFOR»
            	
            }
            
        }
        
		'''
	}
	
	private def generateStatement(ScriptStatement statement) {
		switch statement {
			ScriptDeclaration : statement.generateDeclaration
		}
	}
	
	def generateDeclaration(ScriptDeclaration declaration) {
		val typeName = (declaration.variable as TypedVariable).typeName.toString
		return '''Object «declaration.variable.name»'''
	}
	

}
