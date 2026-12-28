<?php

namespace App\Form;

use Symfony\Component\Form\AbstractType;
use Symfony\Component\Form\Extension\Core\Type\ChoiceType;
use Symfony\Component\Form\Extension\Core\Type\NumberType;
use Symfony\Component\Form\FormBuilderInterface;
use Symfony\Component\OptionsResolver\OptionsResolver;
use Symfony\Component\Validator\Constraints as Assert;

final class ProjectAssignmentType extends AbstractType
{
    public function buildForm(FormBuilderInterface $builder, array $options): void
    {
        if (!$options['editing']) {
            $builder->add('employee_id', ChoiceType::class, [
                'label' => 'Employee',
                'placeholder' => 'Select employee',
                'choices' => array_keys($options['employees']),
                'choice_label' => fn($id) => $options['employees'][$id],
                'constraints' => [new Assert\NotBlank()],
            ]);
        }

        $builder->add('hours_per_week', NumberType::class, [
            'label' => 'Weekly hours',
            'html5' => true,
            'input' => 'string',
            'attr' => [
                'min' => '0.01',
                'max' => '168',
                'step' => '0.01',
            ],
            'constraints' => [
                new Assert\NotBlank(),
                new Assert\Range(
                    min: 0.01,
                    max: 168,
                    notInRangeMessage: 'Weekly hours must be between {{ min }} and {{ max }}.',
                ),
                new Assert\Regex(
                    pattern: '/^\d{1,3}(\.\d{1,2})?$/D',
                    message: 'Enter a maximum of two decimal places.',
                ),
            ],
        ]);
    }

    public function configureOptions(OptionsResolver $resolver): void
    {
        $resolver->setDefaults([
            'data_class' => null,
            'editing' => false,
            'employees' => [],
        ]);

        $resolver->setAllowedTypes('editing', 'bool');
        $resolver->setAllowedTypes('employees', 'array');
    }
}
