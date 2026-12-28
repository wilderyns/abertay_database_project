<?php

namespace App\Form;

use Symfony\Component\Form\AbstractType;
use Symfony\Component\Form\Extension\Core\Type\ChoiceType;
use Symfony\Component\Form\Extension\Core\Type\EmailType;
use Symfony\Component\Form\Extension\Core\Type\HiddenType;
use Symfony\Component\Form\Extension\Core\Type\TelType;
use Symfony\Component\Form\Extension\Core\Type\TextType;
use Symfony\Component\Form\FormBuilderInterface;
use Symfony\Component\OptionsResolver\OptionsResolver;
use Symfony\Component\Validator\Constraints as Assert;
use Symfony\Component\Form\Extension\Core\Type\DateType;
use Symfony\Component\Form\Extension\Core\Type\NumberType;

final class EmployeeType extends AbstractType
{
    public function buildForm(FormBuilderInterface $builder, array $options): void
    {
        $builder
            ->add('first_name', TextType::class, [
                'label' => 'First name',
                'attr' => ['maxlength' => 100],
                'constraints' => [new Assert\NotBlank(), new Assert\Length(max: 100)],
            ])

            ->add('last_name', TextType::class, [
                'label' => 'Last name',
                'attr' => ['maxlength' => 100],
                'constraints' => [new Assert\NotBlank(), new Assert\Length(max: 100)],
            ])

            ->add('email', EmailType::class, [
                'label' => 'Email address',
                'attr' => ['maxlength' => 254],
                'constraints' => [new Assert\NotBlank(), new Assert\Email(), new Assert\Length(max: 254)],
            ])

            ->add('phone', TelType::class, [
                'label' => 'Phone number',
                'attr' => ['maxlength' => 30],
                'constraints' => [
                    new Assert\NotBlank(),
                    new Assert\Length(max: 30),
                    new Assert\Regex(pattern: '/^(?=.*[0-9])[0-9+(). \-]+$/D', message: 'Enter a valid phone number.'),
                ],
            ])

            ->add('phone_type', ChoiceType::class, [
                'label' => 'Phone type',
                'choices' => [
                    'Mobile' => 'mobile',
                    'Landline' => 'landline',
                ],
                'constraints' => [new Assert\NotBlank()],
            ])

            ->add('supervisor_id', ChoiceType::class, [
                'label' => 'Supervisor',
                'choices' => $options['supervisors'],
                'placeholder' => 'Unassigned',
                'required' => false,
            ])

            ->add('national_insurance', TextType::class, [
                'label' => 'National Insurance number',
                'attr' => [
                    'maxlength' => 13,
                    'placeholder' => 'AB123456C',
                ],
                'constraints' => [
                    new Assert\NotBlank(),
                    new Assert\Regex(
                        pattern: '/^[A-Z]{2} ?[0-9]{2} ?[0-9]{2} ?[0-9]{2} ?[A-Z]$/iD',
                        message: 'Enter a valid National Insurance number.',
                    ),
                ],
            ])

            ->add('dob', DateType::class, [
                'label' => 'Date of birth',
                'widget' => 'single_text',
                'input' => 'string',
                'attr' => ['max' => date('Y-m-d')],
                'constraints' => [new Assert\NotBlank(), new Assert\Date(), new Assert\LessThanOrEqual('today')],
            ])

            ->add('address1', TextType::class, [
                'label' => 'Address line 1',
                'attr' => ['maxlength' => 255],
                'constraints' => [new Assert\NotBlank(), new Assert\Length(max: 255)],
            ])

            ->add('address2', TextType::class, [
                'label' => 'Address line 2',
                'required' => false,
                'attr' => ['maxlength' => 255],
                'constraints' => [new Assert\Length(max: 255)],
            ])

            ->add('town', TextType::class, [
                'label' => 'Town / City',
                'attr' => ['maxlength' => 100],
                'constraints' => [new Assert\NotBlank(), new Assert\Length(max: 100)],
            ])

            ->add('county', TextType::class, [
                'label' => 'County',
                'attr' => ['maxlength' => 100],
                'constraints' => [new Assert\Length(max: 100)],
                'required' => false,
            ])

            ->add('postcode', TextType::class, [
                'label' => 'Postcode',
                'attr' => ['maxlength' => 20],
                'constraints' => [new Assert\NotBlank(), new Assert\Length(max: 20)],
            ])

            ->add('salary', NumberType::class, [
                'label' => 'Annual salary (£)',
                'html5' => true,
                'input' => 'string',
                'scale' => 2,
                'attr' => [
                    'min' => 0,
                    'max' => '9999999999.99',
                    'step' => '0.01',
                ],
                'constraints' => [
                    new Assert\NotBlank(),
                    new Assert\PositiveOrZero(),
                    new Assert\LessThanOrEqual(9999999999.99),
                ],
            ])

            ->add('start_date', DateType::class, [
                'label' => 'Start date',
                'widget' => 'single_text',
                'input' => 'string',
                'constraints' => [new Assert\NotBlank(), new Assert\Date()],
            ])

            ->add('end_date', DateType::class, [
                'label' => 'Leaving date',
                'widget' => 'single_text',
                'input' => 'string',
                'required' => false,
                'constraints' => [new Assert\Date()],
            ]);

        // If we're not editing we don't need to worry about locking with version
        if ($options['editing']) {
            $builder->add('version', HiddenType::class);
        }
    }

    public function configureOptions(OptionsResolver $resolver): void
    {
        $resolver->setDefaults([
            'data_class' => null,
            'supervisors' => [],
            'editing' => true,
        ]);

        $resolver->setAllowedTypes('supervisors', 'array');
        $resolver->setAllowedTypes('editing', 'bool');
    }
}
